# analytics/views.py
from rest_framework.decorators import api_view, permission_classes
from rest_framework.permissions import IsAuthenticated
from rest_framework.response import Response
from orders.models import Order, OrderItem
from catalog.models import Medicine

@api_view(["GET"])
@permission_classes([IsAuthenticated])
def dashboard(request):
    user = request.user
    if not user.is_pharmacy:
        return Response({"error": "Not a pharmacy"}, status=403)

    orders = Order.objects.filter(pharmacy=user)
    total_sales = sum(o.total for o in orders)
    orders_count = orders.count()
    low_stock = Medicine.objects.filter(owner=user, stock__lt=5).values("id", "name", "stock")
    top_selling = (
        OrderItem.objects.filter(order__pharmacy=user)
        .values("medicine__name")
        .annotate(count=models.Sum("quantity"))
        .order_by("-count")[:5]
    )

    return Response({
        "total_sales": total_sales,
        "orders_count": orders_count,
        "low_stock": list(low_stock),
        "top_selling": list(top_selling),
    })