# prescriptions/models.py
from django.db import models
from django.conf import settings

class Prescription(models.Model):
    STATUS_CHOICES = [
        ('SUBMITTED', 'Soumise'),
        ('APPROVED', 'Validée'),
        ('REJECTED', 'Rejetée'),
    ]
    user = models.ForeignKey(settings.AUTH_USER_MODEL, on_delete=models.CASCADE, related_name='prescriptions')
    note = models.TextField(blank=True)
    status = models.CharField(max_length=16, choices=STATUS_CHOICES, default='SUBMITTED')
    created_at = models.DateTimeField(auto_now_add=True)

    def __str__(self):
        return f'Prescription {self.id} - {self.user.username}'