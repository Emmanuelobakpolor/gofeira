from django.urls import path
from rest_framework_simplejwt.views import TokenRefreshView

from . import views

urlpatterns = [
    path("signup/", views.SignupView.as_view()),
    path("otp/resend/", views.ResendView.as_view()),
    path("otp/verify/", views.VerifyOTPView.as_view()),
    path("password/set/", views.SetPasswordView.as_view()),
    path("login/", views.LoginView.as_view()),
    path("password/forgot/", views.ForgotPasswordView.as_view()),
    path("password/reset/", views.ResetPasswordView.as_view()),
    path("token/refresh/", TokenRefreshView.as_view()),
    path("me/", views.MeView.as_view()),
]
