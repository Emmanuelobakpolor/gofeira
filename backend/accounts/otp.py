import secrets
from datetime import timedelta

from django.conf import settings
from django.contrib.auth.hashers import check_password, make_password
from django.core.mail import send_mail
from django.core.signing import BadSignature, SignatureExpired, TimestampSigner
from django.utils import timezone

from .models import OTP

OTP_TTL = timedelta(minutes=10)
RESEND_COOLDOWN = timedelta(seconds=60)
MAX_ATTEMPTS = 5
TOKEN_MAX_AGE = 15 * 60

_signer = TimestampSigner(salt="accounts.password-token")


class OTPError(Exception):
    pass


def issue(user, purpose):
    """Create and email a fresh 6-digit code. Raises OTPError if resent too fast."""
    last = user.otps.filter(purpose=purpose).first()
    if last and timezone.now() - last.created_at < RESEND_COOLDOWN:
        raise OTPError("Please wait a minute before requesting another code.")
    user.otps.filter(purpose=purpose, used=False).update(used=True)
    code = f"{secrets.randbelow(10**6):06d}"
    OTP.objects.create(
        user=user,
        purpose=purpose,
        code_hash=make_password(code),
        expires_at=timezone.now() + OTP_TTL,
    )
    send_mail(
        "Your GOFEIRA verification code",
        f"Your code is {code}. It expires in 10 minutes.",
        settings.DEFAULT_FROM_EMAIL,
        [user.email],
    )


def verify(user, purpose, code):
    otp = user.otps.filter(purpose=purpose, used=False).first()
    if not otp or otp.expires_at < timezone.now():
        raise OTPError("Code expired. Request a new one.")
    if otp.attempts >= MAX_ATTEMPTS:
        raise OTPError("Too many attempts. Request a new code.")
    otp.attempts += 1
    if not check_password(code, otp.code_hash):
        otp.save(update_fields=["attempts"])
        raise OTPError("Incorrect code.")
    otp.used = True
    otp.save(update_fields=["attempts", "used"])


def make_token(user, purpose):
    return _signer.sign(f"{user.pk}:{purpose}")


def read_token(token, purpose):
    """Return the user id the token was issued for, or raise OTPError."""
    try:
        value = _signer.unsign(token, max_age=TOKEN_MAX_AGE)
    except SignatureExpired:
        raise OTPError("Session expired. Start again.")
    except BadSignature:
        raise OTPError("Invalid token.")
    user_id, _, tok_purpose = value.partition(":")
    if tok_purpose != purpose:
        raise OTPError("Invalid token.")
    return int(user_id)
