from django.db import models
from django.contrib.auth.models import User

class Vehicle(models.Model):
    make = models.CharField(max_length=50)
    model = models.CharField(max_length=50)
    year = models.IntegerField()
    mileage = models.IntegerField()
    vin = models.CharField(max_length=17, unique=True, null=True, blank=True)
    created_at = models.DateTimeField(auto_now_add=True)

    def __str__(self):
        return f"{self.year} {self.make} {self.model}"

class Driver(models.Model):
    first_name = models.CharField(max_length=50)
    last_name = models.CharField(max_length=50)
    license_number = models.CharField(max_length=20, unique=True)
    license_expiry = models.DateField()
    date_of_birth = models.DateField()
    phone = models.CharField(max_length=15, blank=True)
    email = models.EmailField(blank=True)
    created_at = models.DateTimeField(auto_now_add=True)

    def __str__(self):
        return f"{self.first_name} {self.last_name}"

class Inspection(models.Model):
    INSPECTION_TYPES = [
        ('vehicle', 'Vehicle'),
        ('driver', 'Driver'),
    ]
    STATUS_CHOICES = [
        ('scheduled', 'Scheduled'),
        ('in_progress', 'In Progress'),
        ('completed', 'Completed'),
        ('cancelled', 'Cancelled'),
    ]

    inspection_type = models.CharField(max_length=10, choices=INSPECTION_TYPES)
    vehicle = models.ForeignKey(Vehicle, on_delete=models.CASCADE, null=True, blank=True)
    driver = models.ForeignKey(Driver, on_delete=models.CASCADE, null=True, blank=True)
    scheduled_date = models.DateTimeField()
    status = models.CharField(max_length=15, choices=STATUS_CHOICES, default='scheduled')
    notes = models.TextField(blank=True)
    checked_items = models.JSONField(default=list)
    completed_date = models.DateTimeField(null=True, blank=True)
    cost = models.DecimalField(max_digits=10, decimal_places=2, null=True, blank=True)
    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)

    def __str__(self):
        if self.inspection_type == 'vehicle':
            subject = str(self.vehicle)
        else:
            subject = str(self.driver)
        return f"{self.inspection_type.title()} Inspection for {subject}"

class InspectionImage(models.Model):
    inspection = models.ForeignKey(Inspection, on_delete=models.CASCADE, related_name='images')
    image = models.ImageField(upload_to='inspection_images/')
    description = models.CharField(max_length=255, blank=True)
    uploaded_at = models.DateTimeField(auto_now_add=True)

    def __str__(self):
        return f"Image for {self.inspection} - {self.description}"

class InspectionProcess(models.Model):
    PROCESS_TYPES = [
        ('scheduled', 'Scheduled'),
        ('started', 'Started'),
        ('completed', 'Completed'),
        ('submitted', 'Submitted for Review'),
        ('revised', 'Revised'),
        ('approved', 'Approved'),
        ('commented', 'Commented'),
    ]

    inspection = models.ForeignKey(Inspection, on_delete=models.CASCADE, related_name='processes')
    process_type = models.CharField(max_length=20, choices=PROCESS_TYPES)
    performed_by = models.ForeignKey(User, on_delete=models.CASCADE)
    notes = models.TextField(blank=True)
    timestamp = models.DateTimeField(auto_now_add=True)

    def __str__(self):
        return f"{self.process_type} by {self.performed_by} on {self.inspection}"

class InspectionReport(models.Model):
    inspection = models.OneToOneField(Inspection, on_delete=models.CASCADE)
    inspector = models.ForeignKey(User, on_delete=models.CASCADE, related_name='inspector_reports')
    total_steps = models.IntegerField(default=0)
    completed_steps = models.IntegerField(default=0)
    critical_issues = models.JSONField(default=list)
    recommendations = models.JSONField(default=list)
    estimated_repair_cost = models.DecimalField(max_digits=10, decimal_places=2, null=True, blank=True)
    overall_condition = models.CharField(max_length=50, blank=True)
    next_inspection_due = models.DateField(null=True, blank=True)
    submitted_at = models.DateTimeField(auto_now_add=True)

    def __str__(self):
        return f"Report for {self.inspection}"

class ReportRevision(models.Model):
    report = models.ForeignKey(InspectionReport, on_delete=models.CASCADE, related_name='revisions')
    revised_by = models.ForeignKey(User, on_delete=models.CASCADE)
    changes = models.TextField()
    timestamp = models.DateTimeField(auto_now_add=True)

    def __str__(self):
        return f"Revision by {self.revised_by} on {self.report}"

class ReportComment(models.Model):
    COMMENT_TYPES = [
        ('technician', 'Technician'),
        ('manager', 'Manager'),
        ('customer', 'Customer'),
    ]

    report = models.ForeignKey(InspectionReport, on_delete=models.CASCADE, related_name='comments')
    comment_type = models.CharField(max_length=15, choices=COMMENT_TYPES)
    author = models.ForeignKey(User, on_delete=models.CASCADE)
    comment = models.TextField()
    suggested_actions = models.TextField(blank=True)
    approval_status = models.BooleanField(null=True, blank=True)  # True=approved, False=rejected, Null=pending
    timestamp = models.DateTimeField(auto_now_add=True)

    def __str__(self):
        return f"{self.comment_type} comment by {self.author} on {self.report}"

class DiagnosisSession(models.Model):
    PRIORITY_CHOICES = [
        ('low', 'Low'),
        ('medium', 'Medium'),
        ('urgent', 'Urgent'),
    ]
    
    vehicle = models.ForeignKey(Vehicle, on_delete=models.CASCADE)
    symptoms_description = models.TextField()
    recent_issues = models.TextField(blank=True)
    priority = models.CharField(max_length=10, choices=PRIORITY_CHOICES, default='medium')
    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)

    def __str__(self):
        return f"Diagnosis for {self.vehicle} - {self.created_at.strftime('%Y-%m-%d')}"

class CarPartImage(models.Model):
    diagnosis_session = models.ForeignKey(DiagnosisSession, on_delete=models.CASCADE, related_name='images')
    image = models.ImageField(upload_to='car_parts/')
    part_name = models.CharField(max_length=100, blank=True)
    uploaded_at = models.DateTimeField(auto_now_add=True)

    def __str__(self):
        return f"Image for {self.diagnosis_session} - {self.part_name}"

class DiagnosisResult(models.Model):
    diagnosis_session = models.OneToOneField(DiagnosisSession, on_delete=models.CASCADE)
    identified_parts = models.JSONField(default=list)
    detected_issues = models.JSONField(default=list)
    suggested_actions = models.JSONField(default=list)
    estimated_cost_min = models.DecimalField(max_digits=10, decimal_places=2, null=True, blank=True)
    estimated_cost_max = models.DecimalField(max_digits=10, decimal_places=2, null=True, blank=True)
    estimated_time_hours = models.IntegerField(null=True, blank=True)
    confidence_score = models.FloatField(default=0.0)
    created_at = models.DateTimeField(auto_now_add=True)

    def __str__(self):
        return f"Result for {self.diagnosis_session}"

class KnowledgeBase(models.Model):
    part_name = models.CharField(max_length=100)
    symptoms = models.JSONField(default=list)
    common_issues = models.JSONField(default=list)
    repair_actions = models.JSONField(default=list)
    cost_range_min = models.DecimalField(max_digits=10, decimal_places=2)
    cost_range_max = models.DecimalField(max_digits=10, decimal_places=2)
    repair_time_hours = models.IntegerField()

    def __str__(self):
        return self.part_name