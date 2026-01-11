# catalog/views.py
from rest_framework import viewsets, permissions
from .models import Category, Medicine
from .serializers import CategorySerializer, MedicineSerializer
from .permissions import IsPharmacy
from rest_framework.decorators import action
from rest_framework.response import Response

class CategoryViewSet(viewsets.ModelViewSet):
    queryset = Category.objects.all().order_by('name')
    serializer_class = CategorySerializer
    permission_classes = [permissions.IsAuthenticated]

class MedicineViewSet(viewsets.ModelViewSet):
    serializer_class = MedicineSerializer
    permission_classes = [permissions.IsAuthenticated]

    def get_queryset(self):
        # Les utilisateurs voient tous les médicaments; une pharmacie voit aussi ceux des autres.
        qs = Medicine.objects.select_related('category').all().order_by('name')
        q = self.request.query_params.get('q')
        cat = self.request.query_params.get('category')
        sym = self.request.query_params.get('symptom')
        if q:
            qs = qs.filter(name__icontains=q)
        if cat:
            qs = qs.filter(category__name=cat)
        if sym:
            qs = qs.filter(symptom__icontains=sym)
        return qs

    def perform_create(self, serializer):
        # Réservé aux pharmacies: elles sont propriétaires des médicaments
        serializer.save(owner=self.request.user)

    def get_permissions(self):
        if self.action in ['create', 'update', 'partial_update', 'destroy']:
            return [IsPharmacy()]
        return [permissions.IsAuthenticated()]

    @action(detail=False, methods=['get'], permission_classes=[permissions.IsAuthenticated])
    def popular(self, request):
        qs = self.get_queryset()[:10]
        return Response(self.get_serializer(qs, many=True).data)