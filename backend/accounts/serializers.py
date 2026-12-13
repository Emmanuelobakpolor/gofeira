from django.contrib.auth.password_validation import validate_password
from rest_framework import serializers

from .models import OTP, User


class EmailField(serializers.EmailField):
    def to_internal_value(self, data):
        return super().to_internal_value(data).strip().lower()


class SignupSerializer(serializers.Serializer):
    full_name = serializers.CharField(max_length=150)
    email = EmailField()
    role = serializers.ChoiceField(choices=User.Role.choices, default=User.Role.BUYER)


class EmailSerializer(serializers.Serializer):
    email = EmailField()


class ResendSerializer(EmailSerializer):
    purpose = serializers.ChoiceField(choices=OTP.Purpose.choices)


class VerifySerializer(ResendSerializer):
    code = serializers.RegexField(r"^\d{6}$", error_messages={"invalid": "Enter the 6-digit code."})


class SetPasswordSerializer(serializers.Serializer):
    token = serializers.CharField()
    password = serializers.CharField(write_only=True)

    def validate_password(self, value):
        validate_password(value)
        return value


class LoginSerializer(serializers.Serializer):
    email = EmailField()
    password = serializers.CharField()


class UserSerializer(serializers.ModelSerializer):
    class Meta:
        model = User
        fields = ["id", "email", "full_name", "role", "is_email_verified"]
