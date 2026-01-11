# users/urls.py
from django.urls import path
from .views import RegisterView, MeView
# users/urls.py
from rest_framework.routers import DefaultRouter
from .views import PharmacyViewSet

router = DefaultRouter()
router.register(r'pharmacies', PharmacyViewSet, basename='pharmacy')
urlpatterns = router.urls

urlpatterns = [
    path('register/', RegisterView.as_view(), name='register'),
    path('me/', MeView.as_view(), name='me'),
]