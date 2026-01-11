# prescriptions/serializers.py
from rest_framework import serializers
from .models import Prescription

class PrescriptionSerializer(serializers.ModelSerializer):
    class Meta:
        model = Prescription
        fields = ['id', 'user', 'note', 'status', 'created_at']
        read_only_fields = ['user', 'created_at', 'status']