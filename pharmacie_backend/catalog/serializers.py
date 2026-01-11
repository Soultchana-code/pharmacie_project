# catalog/serializers.py
from rest_framework import serializers
from .models import Category, Medicine

class CategorySerializer(serializers.ModelSerializer):
    class Meta:
        model = Category
        fields = ['id', 'name', 'description']

class MedicineSerializer(serializers.ModelSerializer):
    category_name = serializers.CharField(source='category.name', read_only=True)
    class Meta:
        model = Medicine
        fields = ['id', 'name', 'category', 'category_name', 'symptom', 'price', 'stock', 'owner']
        read_only_fields = ['owner']