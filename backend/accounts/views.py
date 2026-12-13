from django.contrib.auth import authenticate
from rest_framework import status
from rest_framework.permissions import AllowAny, IsAuthenticated
from rest_framework.response import Response
from rest_framework.throttling import AnonRateThrottle
from rest_framework.views import APIView
from rest_framework_simplejwt.tokens import RefreshToken

from . import otp
from .models import OTP, User
from .serializers import (
    EmailSerializer,
    LoginSerializer,
    ResendSerializer,
    SetPasswordSerializer,
    SignupSerializer,
    UserSerializer,
    VerifySerializer,
)

SENT = {"detail": "If the account exists, a code has been sent."}


class AuthThrottle(AnonRateThrottle):
    scope = "auth"


class PublicView(APIView):
    permission_classes = [AllowAny]
    authentication_classes = []
    throttle_classes = [AuthThrottle]


def tokens_for(user):
    refresh = RefreshToken.for_user(user)
    return {
        "access": str(refresh.access_token),
        "refresh": str(refresh),
        "user": UserSerializer(user).data,
    }


def send_code(user, purpose):
    """Email a code; returns a 429 Response if resent too fast, else None."""
    try:
        otp.issue(user, purpose)
    except otp.OTPError as e:
        return Response({"detail": str(e)}, status=status.HTTP_429_TOO_MANY_REQUESTS)
    return None


def user_from_token(token, purpose):
    try:
        return User.objects.get(pk=otp.read_token(token, purpose), is_active=True)
    except otp.OTPError as e:
        raise _Bad(str(e))
    except User.DoesNotExist:
        raise _Bad("Invalid token.")


class _Bad(Exception):
    pass


class SignupView(PublicView):
    def post(self, request):
        s = SignupSerializer(data=request.data)
        s.is_valid(raise_exception=True)
        d = s.validated_data
        user = User.objects.filter(email=d["email"]).first()
        if user and user.has_usable_password():
            return Response(
                {"detail": "An account with this email already exists."},
                status=status.HTTP_409_CONFLICT,
            )
        if not user:
            user = User.objects.create_user(d["email"], full_name=d["full_name"], role=d["role"])
        else:  # unfinished signup: let the person start over
            user.full_name, user.role = d["full_name"], d["role"]
            user.save(update_fields=["full_name", "role"])
        return send_code(user, OTP.Purpose.SIGNUP) or Response(SENT, status=status.HTTP_201_CREATED)


class ResendView(PublicView):
    def post(self, request):
        s = ResendSerializer(data=request.data)
        s.is_valid(raise_exception=True)
        user = User.objects.filter(email=s.validated_data["email"], is_active=True).first()
        if user:
            blocked = send_code(user, s.validated_data["purpose"])
            if blocked:
                return blocked
        return Response(SENT)


class VerifyOTPView(PublicView):
    def post(self, request):
        s = VerifySerializer(data=request.data)
        s.is_valid(raise_exception=True)
        d = s.validated_data
        user = User.objects.filter(email=d["email"], is_active=True).first()
        if not user:
            return Response({"detail": "Incorrect code."}, status=status.HTTP_400_BAD_REQUEST)
        try:
            otp.verify(user, d["purpose"], d["code"])
        except otp.OTPError as e:
            return Response({"detail": str(e)}, status=status.HTTP_400_BAD_REQUEST)
        if d["purpose"] == OTP.Purpose.SIGNUP and not user.is_email_verified:
            user.is_email_verified = True
            user.save(update_fields=["is_email_verified"])
        return Response({"token": otp.make_token(user, d["purpose"])})


class SetPasswordView(PublicView):
    """Finish signup: choose a password after the email is verified. Logs the user in."""

    def post(self, request):
        s = SetPasswordSerializer(data=request.data)
        s.is_valid(raise_exception=True)
        try:
            user = user_from_token(s.validated_data["token"], OTP.Purpose.SIGNUP)
        except _Bad as e:
            return Response({"detail": str(e)}, status=status.HTTP_400_BAD_REQUEST)
        if user.has_usable_password():
            return Response({"detail": "Password already set."}, status=status.HTTP_400_BAD_REQUEST)
        user.set_password(s.validated_data["password"])
        user.save(update_fields=["password"])
        return Response(tokens_for(user), status=status.HTTP_201_CREATED)


class LoginView(PublicView):
    def post(self, request):
        s = LoginSerializer(data=request.data)
        s.is_valid(raise_exception=True)
        user = authenticate(request, username=s.validated_data["email"], password=s.validated_data["password"])
        if not user or not user.is_email_verified:
            return Response({"detail": "Incorrect email or password."}, status=status.HTTP_401_UNAUTHORIZED)
        return Response(tokens_for(user))


class ForgotPasswordView(PublicView):
    def post(self, request):
        s = EmailSerializer(data=request.data)
        s.is_valid(raise_exception=True)
        user = User.objects.filter(
            email=s.validated_data["email"], is_active=True, is_email_verified=True
        ).first()
        if user:
            blocked = send_code(user, OTP.Purpose.RESET)
            if blocked:
                return blocked
        return Response(SENT)


class ResetPasswordView(PublicView):
    def post(self, request):
        s = SetPasswordSerializer(data=request.data)
        s.is_valid(raise_exception=True)
        try:
            user = user_from_token(s.validated_data["token"], OTP.Purpose.RESET)
        except _Bad as e:
            return Response({"detail": str(e)}, status=status.HTTP_400_BAD_REQUEST)
        user.set_password(s.validated_data["password"])
        user.save(update_fields=["password"])
        return Response({"detail": "Password updated."})


class MeView(APIView):
    permission_classes = [IsAuthenticated]

    def get(self, request):
        return Response(UserSerializer(request.user).data)
