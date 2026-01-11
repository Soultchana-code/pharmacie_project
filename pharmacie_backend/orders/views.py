# orders/views.py
from rest_framework import viewsets, permissions
from .models import Order
from .serializers import OrderSerializer
from .permissions import IsPharmacy
from rest_framework.decorators import action
from rest_framework.response import Response

class OrderViewSet(viewsets.ModelViewSet):
    serializer_class = OrderSerializer
    permission_classes = [permissions.IsAuthenticated]

    def get_queryset(self):
        user = self.request.user
        # L'utilisateur voit ses commandes; une pharmacie voit les commandes reçues
        if user.is_pharmacy:
            return Order.objects.filter(pharmacy=user).order_by('-created_at')
        return Order.objects.filter(user=user).order_by('-created_at')

    def perform_create(self, serializer):
        # Lors de la création, l’utilisateur crée la commande; la pharmacie est choisie côté client
        serializer.save(user=self.request.user)

    def get_permissions(self):
        if self.action in ['update', 'partial_update']:
            # Pharmacie seule peut changer le statut
            return [IsPharmacy()]
        return super().get_permissions()

    @action(detail=True, methods=['post'], permission_classes=[IsPharmacy])
    def set_status(self, request, pk=None):
        order = self.get_object()
        status = request.data.get('status')
        if status not in dict(Order.STATUS_CHOICES):
            return Response({'detail': 'Statut invalide'}, status=400)
        order.status = status
        order.save()
        return Response(OrderSerializer(order).data)