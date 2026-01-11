# payments/urls.py
from django.urls import path
from .views import PaymentViewSet

payment_init = PaymentViewSet.as_view({"post": "init"})
payment_status = PaymentViewSet.as_view({"get": "status"})

urlpatterns = [
    path("orange-money/init/", payment_init, name="om_init"),
    path("orange-money/status/<str:pk>/", payment_status, name="om_status"),
]