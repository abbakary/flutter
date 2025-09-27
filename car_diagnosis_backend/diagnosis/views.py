from rest_framework import viewsets, status
from rest_framework.decorators import action
from rest_framework.response import Response
from rest_framework.parsers import MultiPartParser, FormParser, JSONParser
from django.shortcuts import get_object_or_404
from .models import Vehicle, Driver, Inspection, InspectionImage, InspectionProcess, InspectionReport, ReportRevision, ReportComment, DiagnosisSession, CarPartImage, DiagnosisResult
from .serializers import (
    VehicleSerializer, DriverSerializer, InspectionSerializer, InspectionImageSerializer,
    InspectionProcessSerializer, InspectionReportSerializer, ReportRevisionSerializer,
    ReportCommentSerializer, DiagnosisSessionSerializer,
    CarPartImageSerializer, DiagnosisResultSerializer
)
from .ai_engine import DiagnosisAI

class VehicleViewSet(viewsets.ModelViewSet):
    queryset = Vehicle.objects.all()
    serializer_class = VehicleSerializer

class DiagnosisSessionViewSet(viewsets.ModelViewSet):
    queryset = DiagnosisSession.objects.all()
    serializer_class = DiagnosisSessionSerializer
    parser_classes = (JSONParser, MultiPartParser, FormParser)

    @action(detail=True, methods=['post'], parser_classes=[MultiPartParser, FormParser])
    def upload_image(self, request, pk=None):
        session = self.get_object()
        image_data = request.data.copy()
        image_data['diagnosis_session'] = session.id
        
        serializer = CarPartImageSerializer(data=image_data)
        if serializer.is_valid():
            serializer.save()
            return Response(serializer.data, status=status.HTTP_201_CREATED)
        return Response(serializer.errors, status=status.HTTP_400_BAD_REQUEST)

    @action(detail=True, methods=['post'])
    def run_diagnosis(self, request, pk=None):
        session = self.get_object()
        ai_engine = DiagnosisAI()
        
        # Get vehicle info
        vehicle_info = {
            'make': session.vehicle.make,
            'model': session.vehicle.model,
            'year': session.vehicle.year,
            'mileage': session.vehicle.mileage
        }
        
        # Identify parts from symptoms
        identified_parts = ai_engine.identify_parts_from_text(session.symptoms_description)
        
        # Generate diagnosis
        diagnosis_data = ai_engine.generate_diagnosis(
            session.symptoms_description, 
            identified_parts, 
            vehicle_info
        )
        
        # Create or update diagnosis result
        result, created = DiagnosisResult.objects.get_or_create(
            diagnosis_session=session,
            defaults=diagnosis_data
        )
        
        if not created:
            for key, value in diagnosis_data.items():
                setattr(result, key, value)
            result.save()
        
        serializer = DiagnosisResultSerializer(result)
        return Response(serializer.data)

    @action(detail=True, methods=['get'])
    def generate_report(self, request, pk=None):
        session = self.get_object()
        try:
            result = session.diagnosisresult
        except DiagnosisResult.DoesNotExist:
            return Response(
                {'error': 'No diagnosis result found. Run diagnosis first.'}, 
                status=status.HTTP_404_NOT_FOUND
            )
        
        report = {
            'vehicle_info': {
                'make': session.vehicle.make,
                'model': session.vehicle.model,
                'year': session.vehicle.year,
                'mileage': session.vehicle.mileage
            },
            'diagnosis_date': session.created_at.strftime('%Y-%m-%d %H:%M'),
            'symptoms': session.symptoms_description,
            'identified_parts': result.identified_parts,
            'detected_issues': result.detected_issues,
            'suggested_actions': result.suggested_actions,
            'priority': session.priority,
            'cost_estimate': {
                'min': float(result.estimated_cost_min) if result.estimated_cost_min else 0,
                'max': float(result.estimated_cost_max) if result.estimated_cost_max else 0
            },
            'estimated_time_hours': result.estimated_time_hours,
            'confidence_score': result.confidence_score
        }
        
        return Response(report)

class CarPartImageViewSet(viewsets.ModelViewSet):
    queryset = CarPartImage.objects.all()
    serializer_class = CarPartImageSerializer
    parser_classes = (MultiPartParser, FormParser)

class DriverViewSet(viewsets.ModelViewSet):
    queryset = Driver.objects.all()
    serializer_class = DriverSerializer

class InspectionViewSet(viewsets.ModelViewSet):
    queryset = Inspection.objects.all()
    serializer_class = InspectionSerializer
    parser_classes = (JSONParser, MultiPartParser, FormParser)

    @action(detail=True, methods=['post'], parser_classes=[MultiPartParser, FormParser])
    def upload_image(self, request, pk=None):
        inspection = self.get_object()
        image_data = request.data.copy()
        image_data['inspection'] = inspection.id

        serializer = InspectionImageSerializer(data=image_data)
        if serializer.is_valid():
            serializer.save()
            return Response(serializer.data, status=status.HTTP_201_CREATED)
        return Response(serializer.errors, status=status.HTTP_400_BAD_REQUEST)

    @action(detail=True, methods=['post'])
    def add_process(self, request, pk=None):
        inspection = self.get_object()
        process_data = request.data.copy()
        process_data['inspection'] = inspection.id

        serializer = InspectionProcessSerializer(data=process_data)
        if serializer.is_valid():
            serializer.save()
            return Response(serializer.data, status=status.HTTP_201_CREATED)
        return Response(serializer.errors, status=status.HTTP_400_BAD_REQUEST)

    @action(detail=True, methods=['post'])
    def submit_report(self, request, pk=None):
        inspection = self.get_object()
        report_data = request.data.copy()
        report_data['inspection'] = inspection.id

        serializer = InspectionReportSerializer(data=report_data)
        if serializer.is_valid():
            serializer.save()
            # Update inspection status
            inspection.status = 'completed'
            inspection.save()
            return Response(serializer.data, status=status.HTTP_201_CREATED)
        return Response(serializer.errors, status=status.HTTP_400_BAD_REQUEST)

class InspectionImageViewSet(viewsets.ModelViewSet):
    queryset = InspectionImage.objects.all()
    serializer_class = InspectionImageSerializer
    parser_classes = (MultiPartParser, FormParser)

class InspectionProcessViewSet(viewsets.ModelViewSet):
    queryset = InspectionProcess.objects.all()
    serializer_class = InspectionProcessSerializer

class InspectionReportViewSet(viewsets.ModelViewSet):
    queryset = InspectionReport.objects.all()
    serializer_class = InspectionReportSerializer

    @action(detail=True, methods=['post'])
    def add_revision(self, request, pk=None):
        report = self.get_object()
        revision_data = request.data.copy()
        revision_data['report'] = report.id

        serializer = ReportRevisionSerializer(data=revision_data)
        if serializer.is_valid():
            serializer.save()
            return Response(serializer.data, status=status.HTTP_201_CREATED)
        return Response(serializer.errors, status=status.HTTP_400_BAD_REQUEST)

    @action(detail=True, methods=['post'])
    def add_comment(self, request, pk=None):
        report = self.get_object()
        comment_data = request.data.copy()
        comment_data['report'] = report.id

        serializer = ReportCommentSerializer(data=comment_data)
        if serializer.is_valid():
            serializer.save()
            return Response(serializer.data, status=status.HTTP_201_CREATED)
        return Response(serializer.errors, status=status.HTTP_400_BAD_REQUEST)

class ReportRevisionViewSet(viewsets.ModelViewSet):
    queryset = ReportRevision.objects.all()
    serializer_class = ReportRevisionSerializer

class ReportCommentViewSet(viewsets.ModelViewSet):
    queryset = ReportComment.objects.all()
    serializer_class = ReportCommentSerializer