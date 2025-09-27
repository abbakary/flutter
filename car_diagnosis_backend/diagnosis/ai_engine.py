import json
from .models import KnowledgeBase

class DiagnosisAI:
    def __init__(self):
        self.part_keywords = {
            'engine': ['engine', 'motor', 'block', 'cylinder', 'piston'],
            'brake': ['brake', 'brakes', 'pad', 'rotor', 'disc'],
            'transmission': ['transmission', 'gearbox', 'clutch', 'gear'],
            'suspension': ['suspension', 'shock', 'strut', 'spring'],
            'exhaust': ['exhaust', 'muffler', 'pipe', 'catalytic'],
            'battery': ['battery', 'electrical', 'alternator', 'starter'],
            'tire': ['tire', 'wheel', 'rim', 'tread'],
            'oil': ['oil', 'fluid', 'leak', 'filter']
        }
        
        self.symptom_patterns = {
            'noise': ['noise', 'sound', 'grinding', 'squeaking', 'rattling', 'knocking'],
            'vibration': ['vibration', 'shaking', 'wobble', 'trembling'],
            'leak': ['leak', 'dripping', 'fluid', 'puddle'],
            'performance': ['slow', 'sluggish', 'power', 'acceleration', 'stalling'],
            'visual': ['crack', 'wear', 'damage', 'rust', 'corrosion']
        }

    def analyze_symptoms(self, symptoms_text):
        symptoms_text = symptoms_text.lower()
        detected_symptoms = []
        
        for symptom_type, keywords in self.symptom_patterns.items():
            if any(keyword in symptoms_text for keyword in keywords):
                detected_symptoms.append(symptom_type)
        
        return detected_symptoms

    def identify_parts_from_text(self, text):
        text = text.lower()
        identified_parts = []
        
        for part, keywords in self.part_keywords.items():
            if any(keyword in text for keyword in keywords):
                identified_parts.append(part)
        
        return identified_parts

    def generate_diagnosis(self, symptoms, identified_parts, vehicle_info):
        diagnosis = {
            'identified_parts': identified_parts,
            'detected_issues': [],
            'suggested_actions': [],
            'confidence_score': 0.7,
            'estimated_cost_min': 50,
            'estimated_cost_max': 500,
            'estimated_time_hours': 2
        }

        # Simple rule-based diagnosis
        detected_symptoms = self.analyze_symptoms(symptoms)
        
        if 'brake' in identified_parts and 'noise' in detected_symptoms:
            diagnosis['detected_issues'].append('Worn brake pads')
            diagnosis['suggested_actions'].append('Replace brake pads')
            diagnosis['estimated_cost_min'] = 150
            diagnosis['estimated_cost_max'] = 300
            diagnosis['estimated_time_hours'] = 2

        if 'engine' in identified_parts and 'noise' in detected_symptoms:
            diagnosis['detected_issues'].append('Engine knock or timing issue')
            diagnosis['suggested_actions'].append('Check engine timing and oil quality')
            diagnosis['estimated_cost_min'] = 200
            diagnosis['estimated_cost_max'] = 800
            diagnosis['estimated_time_hours'] = 4

        if 'transmission' in identified_parts and 'performance' in detected_symptoms:
            diagnosis['detected_issues'].append('Transmission slipping')
            diagnosis['suggested_actions'].append('Check transmission fluid and filter')
            diagnosis['estimated_cost_min'] = 300
            diagnosis['estimated_cost_max'] = 1500
            diagnosis['estimated_time_hours'] = 6

        if not diagnosis['detected_issues']:
            diagnosis['detected_issues'].append('General inspection needed')
            diagnosis['suggested_actions'].append('Comprehensive vehicle inspection recommended')

        return diagnosis

    def analyze_image_placeholder(self, image_path):
        # Placeholder for image analysis
        # In a real implementation, this would use computer vision
        return {
            'detected_parts': ['engine', 'brake'],
            'visible_damage': ['wear', 'corrosion'],
            'confidence': 0.8
        }