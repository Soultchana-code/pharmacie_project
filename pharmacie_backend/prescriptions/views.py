# prescriptions/views.py
from rest_framework import viewsets, permissions
from .models import Prescription
from .serializers import PrescriptionSerializer
from orders.permissions import IsPharmacy
from rest_framework.decorators import action
from rest_framework.response import Response

class PrescriptionViewSet(viewsets.ModelViewSet):
    serializer_class = PrescriptionSerializer

    def get_permissions(self):
        if self.action in ['approve', 'reject', 'list_all']:
            return [IsPharmacy()]
        return [permissions.IsAuthenticated()]

    def get_queryset(self):
        user = self.request.user
        if user.is_pharmacy:
            # Une pharmacie voit toutes les prescriptions
            return Prescription.objects.all().order_by('-created_at')
        return Prescription.objects.filter(user=user).order_by('-created_at')

    def perform_create(self, serializer):
        serializer.save(user=self.request.user)

    @action(detail=True, methods=['post'])
    def approve(self, request, pk=None):
        presc = self.get_object()
        presc.status = 'APPROVED'
        presc.save()
        return Response(PrescriptionSerializer(presc).data)

    @action(detail=True, methods=['post'])
    def reject(self, request, pk=None):
        presc = self.get_object()
        presc.status = 'REJECTED'
        presc.save()
        return Response(PrescriptionSerializer(presc).data)

    @action(detail=False, methods=['get'])
    def list_all(self, request):
        qs = Prescription.objects.all().order_by('-created_at')
        return Response(PrescriptionSerializer(qs, many=True).data)