# orders/models.py
from django.db import models
from django.conf import settings
from catalog.models import Medicine

class Order(models.Model):
    STATUS_CHOICES = [
        ('PENDING', 'En attente'),
        ('PROCESSING', 'En cours'),
        ('DELIVERED', 'Livré'),
        ('CANCELLED', 'Annulé'),
    ]
    user = models.ForeignKey(settings.AUTH_USER_MODEL, on_delete=models.CASCADE, related_name='orders')
    pharmacy = models.ForeignKey(settings.AUTH_USER_MODEL, on_delete=models.PROTECT, related_name='received_orders')
    status = models.CharField(max_length=16, choices=STATUS_CHOICES, default='PENDING')
    address = models.CharField(max_length=256)
    created_at = models.DateTimeField(auto_now_add=True)

    @property
    def total(self):
        return sum([it.quantity * it.unit_price for it in self.items.all()])

class OrderItem(models.Model):
    order = models.ForeignKey(Order, on_delete=models.CASCADE, related_name='items')
    medicine = models.ForeignKey(Medicine, on_delete=models.PROTECT)
    name = models.CharField(max_length=128)
    quantity = models.PositiveIntegerField()
    unit_price = models.DecimalField(max_digits=10, decimal_places=2)