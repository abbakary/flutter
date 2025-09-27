from django.urls import path, include
from rest_framework.routers import DefaultRouter
from . import views

router = DefaultRouter()
router.register(r'vehicles', views.VehicleViewSet)
router.register(r'drivers', views.DriverViewSet)
router.register(r'inspections', views.InspectionViewSet)
router.register(r'inspection-images', views.InspectionImageViewSet)
router.register(r'inspection-processes', views.InspectionProcessViewSet)
router.register(r'inspection-reports', views.InspectionReportViewSet)
router.register(r'report-revisions', views.ReportRevisionViewSet)
router.register(r'report-comments', views.ReportCommentViewSet)
router.register(r'diagnosis-sessions', views.DiagnosisSessionViewSet)
router.register(r'images', views.CarPartImageViewSet)

urlpatterns = [
    path('api/', include(router.urls)),
]