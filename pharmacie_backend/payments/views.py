# payments/views.py
import uuid
from rest_framework import status, viewsets
from rest_framework.decorators import action
from rest_framework.response import Response
from .models import Payment
from .serializers import PaymentSerializer
from orders.models import Order

class PaymentViewSet(viewsets.ViewSet):
    @action(detail=False, methods=["post"])
    def init(self, request):
        order_id = request.data.get("order_id")
        phone = request.data.get("phone_number")
        amount = request.data.get("amount")
        order = Order.objects.get(id=order_id)

        tx_id = str(uuid.uuid4())
        payment = Payment.objects.create(
            order=order,
            user=request.user,
            phone_number=phone,
            amount=amount,
            transaction_id=tx_id,
        )
        # ⚡ Ici tu intègres l’API Orange Money réelle si dispo
        return Response({"transaction_id": tx_id, "status": payment.status})

    @action(detail=True, methods=["get"])
    def status(self, request, pk=None):
        payment = Payment.objects.get(transaction_id=pk)
        return Response({"status": payment.status})