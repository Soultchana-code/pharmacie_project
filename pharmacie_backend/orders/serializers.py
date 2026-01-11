# orders/serializers.py
from rest_framework import serializers
from .models import Order, OrderItem

class OrderItemSerializer(serializers.ModelSerializer):
    class Meta:
        model = OrderItem
        fields = ['medicine', 'name', 'quantity', 'unit_price']

class OrderSerializer(serializers.ModelSerializer):
    items = OrderItemSerializer(many=True)
    total = serializers.DecimalField(max_digits=10, decimal_places=2, read_only=True)
    pharmacy_name = serializers.CharField(source='pharmacy.username', read_only=True)

    class Meta:
        model = Order
        fields = ['id', 'user', 'pharmacy', 'pharmacy_name', 'status', 'address', 'created_at', 'items', 'total']
        read_only_fields = ['user', 'created_at', 'total']

    def create(self, validated_data):
        items_data = validated_data.pop('items', [])
        order = Order.objects.create(**validated_data)
        for it in items_data:
            OrderItem.objects.create(order=order, **it)
        return order