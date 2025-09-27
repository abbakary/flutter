from rest_framework import serializers
from .models import Vehicle, Driver, Inspection, InspectionImage, InspectionProcess, InspectionReport, ReportRevision, ReportComment, DiagnosisSession, CarPartImage, DiagnosisResult, KnowledgeBase

class VehicleSerializer(serializers.ModelSerializer):
    class Meta:
        model = Vehicle
        fields = '__all__'

class CarPartImageSerializer(serializers.ModelSerializer):
    class Meta:
        model = CarPartImage
        fields = '__all__'

class DiagnosisSessionSerializer(serializers.ModelSerializer):
    images = CarPartImageSerializer(many=True, read_only=True)
    
    class Meta:
        model = DiagnosisSession
        fields = '__all__'

class DiagnosisResultSerializer(serializers.ModelSerializer):
    class Meta:
        model = DiagnosisResult
        fields = '__all__'

class KnowledgeBaseSerializer(serializers.ModelSerializer):
    class Meta:
        model = KnowledgeBase
        fields = '__all__'

class DriverSerializer(serializers.ModelSerializer):
    class Meta:
        model = Driver
        fields = '__all__'

class InspectionImageSerializer(serializers.ModelSerializer):
    class Meta:
        model = InspectionImage
        fields = '__all__'

class InspectionProcessSerializer(serializers.ModelSerializer):
    performed_by = serializers.StringRelatedField()
    class Meta:
        model = InspectionProcess
        fields = '__all__'

class InspectionReportSerializer(serializers.ModelSerializer):
    inspector = serializers.StringRelatedField()
    revisions = serializers.StringRelatedField(many=True, read_only=True)
    comments = serializers.StringRelatedField(many=True, read_only=True)
    class Meta:
        model = InspectionReport
        fields = '__all__'

class ReportRevisionSerializer(serializers.ModelSerializer):
    revised_by = serializers.StringRelatedField()
    class Meta:
        model = ReportRevision
        fields = '__all__'

class ReportCommentSerializer(serializers.ModelSerializer):
    author = serializers.StringRelatedField()
    class Meta:
        model = ReportComment
        fields = '__all__'

class InspectionSerializer(serializers.ModelSerializer):
    vehicle = VehicleSerializer(read_only=True)
    driver = DriverSerializer(read_only=True)
    images = InspectionImageSerializer(many=True, read_only=True)
    processes = InspectionProcessSerializer(many=True, read_only=True)
    report = InspectionReportSerializer(read_only=True)
    class Meta:
        model = Inspection
        fields = '__all__'