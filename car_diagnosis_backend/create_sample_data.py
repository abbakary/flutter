import os
import django

os.environ.setdefault('DJANGO_SETTINGS_MODULE', 'car_diagnosis_backend.settings')
django.setup()

from diagnosis.models import KnowledgeBase

# Create sample knowledge base entries
knowledge_entries = [
    {
        'part_name': 'brake',
        'symptoms': ['squeaking', 'grinding', 'noise when braking', 'vibration'],
        'common_issues': ['Worn brake pads', 'Warped rotors', 'Low brake fluid'],
        'repair_actions': ['Replace brake pads', 'Resurface or replace rotors', 'Check brake fluid'],
        'cost_range_min': 150,
        'cost_range_max': 400,
        'repair_time_hours': 2
    },
    {
        'part_name': 'engine',
        'symptoms': ['knocking', 'rough idle', 'loss of power', 'strange noise'],
        'common_issues': ['Engine knock', 'Timing issues', 'Oil problems', 'Spark plug issues'],
        'repair_actions': ['Check engine timing', 'Change oil', 'Replace spark plugs', 'Engine inspection'],
        'cost_range_min': 200,
        'cost_range_max': 1200,
        'repair_time_hours': 4
    },
    {
        'part_name': 'transmission',
        'symptoms': ['slipping', 'hard shifting', 'delayed engagement', 'fluid leak'],
        'common_issues': ['Low transmission fluid', 'Worn clutch', 'Internal damage'],
        'repair_actions': ['Check transmission fluid', 'Replace filter', 'Transmission service'],
        'cost_range_min': 300,
        'cost_range_max': 2000,
        'repair_time_hours': 6
    }
]

for entry in knowledge_entries:
    kb, created = KnowledgeBase.objects.get_or_create(
        part_name=entry['part_name'],
        defaults=entry
    )
    if created:
        print(f"Created knowledge base entry for {entry['part_name']}")
    else:
        print(f"Knowledge base entry for {entry['part_name']} already exists")

print("Sample data creation completed!")