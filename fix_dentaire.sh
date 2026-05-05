#!/bin/bash
# fix_dentaire_complet.sh

cd /root/clinique_dentaire
source venv/bin/activate

echo "=== CORRECTION COMPLÈTE CLINIQUE DENTAIRE ==="

# 1. Vérifier et créer les templates manquants
mkdir -p core/templates/core

# Template dashboard
cat > core/templates/core/dashboard.html << 'EOF'
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Clinique Dentaire OMEGA</title>
    <style>
        * { margin: 0; padding: 0; box-sizing: border-box; }
        body { font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif; background: #f5f5f5; }
        .header { background: #2c3e50; color: white; padding: 20px; text-align: center; }
        .container { max-width: 1200px; margin: 20px auto; padding: 20px; }
        .stats { display: grid; grid-template-columns: repeat(auto-fit, minmax(250px, 1fr)); gap: 20px; margin-bottom: 30px; }
        .stat-card { background: white; padding: 25px; border-radius: 10px; box-shadow: 0 2px 5px rgba(0,0,0,0.1); text-align: center; }
        .stat-number { font-size: 48px; font-weight: bold; color: #3498db; }
        .stat-label { color: #7f8c8d; margin-top: 10px; }
        .menu { background: white; border-radius: 10px; padding: 20px; box-shadow: 0 2px 5px rgba(0,0,0,0.1); }
        .menu h3 { margin-bottom: 15px; color: #2c3e50; }
        .menu-grid { display: grid; grid-template-columns: repeat(auto-fit, minmax(200px, 1fr)); gap: 15px; }
        .menu-item { background: #ecf0f1; padding: 15px; text-align: center; border-radius: 8px; text-decoration: none; color: #2c3e50; transition: all 0.3s; }
        .menu-item:hover { background: #3498db; color: white; transform: translateY(-2px); }
        .footer { text-align: center; padding: 20px; color: #7f8c8d; margin-top: 30px; }
    </style>
</head>
<body>
    <div class="header">
        <h1>🦷 Clinique Dentaire OMEGA</h1>
        <p>Solution complète de gestion dentaire</p>
    </div>
    <div class="container">
        <div class="stats">
            <div class="stat-card">
                <div class="stat-number">{{ patients_count }}</div>
                <div class="stat-label">Patients</div>
            </div>
            <div class="stat-card">
                <div class="stat-number">{{ rdv_count }}</div>
                <div class="stat-label">Rendez-vous</div>
            </div>
            <div class="stat-card">
                <div class="stat-number">{{ radiographies_count }}</div>
                <div class="stat-label">Radiographies</div>
            </div>
        </div>
        <div class="menu">
            <h3>📋 Menu Principal</h3>
            <div class="menu-grid">
                <a href="/patients/" class="menu-item">👥 Patients</a>
                <a href="/rendezvous/" class="menu-item">📅 Rendez-vous</a>
                <a href="/radiographies/" class="menu-item">🩻 Radiographies</a>
                <a href="/admin/" class="menu-item">⚙️ Administration</a>
            </div>
        </div>
    </div>
    <div class="footer">
        <p>Omega Business Suite - Clinique Dentaire © 2026</p>
    </div>
</body>
</html>
EOF

# Template patient_list
cat > core/templates/core/patient_list.html << 'EOF'
<!DOCTYPE html>
<html>
<head>
    <title>Liste des patients - Clinique Dentaire</title>
    <style>
        body { font-family: Arial, sans-serif; margin: 20px; }
        .header { background: #2c3e50; color: white; padding: 15px; margin-bottom: 20px; }
        .btn { display: inline-block; padding: 10px 15px; background: #3498db; color: white; text-decoration: none; border-radius: 5px; margin: 10px 0; }
        table { width: 100%; border-collapse: collapse; }
        th, td { padding: 10px; border: 1px solid #ddd; text-align: left; }
        th { background: #f2f2f2; }
        tr:hover { background: #f5f5f5; }
    </style>
</head>
<body>
    <div class="header">
        <h1>👥 Liste des patients</h1>
    </div>
    <div class="container">
        <a href="/" class="btn">← Retour</a>
        <a href="/patients/create/" class="btn">➕ Nouveau patient</a>
        <table>
            <thead>
                <tr><th>ID</th><th>Nom</th><th>Prénom</th><th>Téléphone</th><th>Email</th><th>Actions</th></tr>
            </thead>
            <tbody>
                {% for patient in patients %}
                <tr>
                    <td>{{ patient.id }}</td>
                    <td>{{ patient.nom }}</td>
                    <td>{{ patient.prenom }}</td>
                    <td>{{ patient.telephone|default:"-" }}</td>
                    <td>{{ patient.email|default:"-" }}</td>
                    <td><a href="/patients/{{ patient.id }}/">Voir</a></td>
                </tr>
                {% empty %}
                <tr><td colspan="6">Aucun patient enregistré</td></tr>
                {% endfor %}
            </tbody>
        </table>
    </div>
</body>
</html>
EOF

# Template patient_form
cat > core/templates/core/patient_form.html << 'EOF'
<!DOCTYPE html>
<html>
<head>
    <title>Formulaire patient - Clinique Dentaire</title>
    <style>
        body { font-family: Arial, sans-serif; margin: 20px; }
        .header { background: #2c3e50; color: white; padding: 15px; margin-bottom: 20px; }
        form { max-width: 500px; }
        label { display: block; margin-top: 10px; font-weight: bold; }
        input, select, textarea { width: 100%; padding: 8px; margin-top: 5px; border: 1px solid #ddd; border-radius: 4px; }
        button { margin-top: 20px; padding: 10px 20px; background: #3498db; color: white; border: none; border-radius: 5px; cursor: pointer; }
    </style>
</head>
<body>
    <div class="header">
        <h1>📝 Formulaire patient</h1>
    </div>
    <div class="container">
        <form method="post">
            {% csrf_token %}
            {{ form.as_p }}
            <button type="submit">Enregistrer</button>
        </form>
        <a href="/patients/">← Retour à la liste</a>
    </div>
</body>
</html>
EOF

# Template patient_detail
cat > core/templates/core/patient_detail.html << 'EOF'
<!DOCTYPE html>
<html>
<head>
    <title>Détails patient - Clinique Dentaire</title>
    <style>
        body { font-family: Arial, sans-serif; margin: 20px; }
        .header { background: #2c3e50; color: white; padding: 15px; margin-bottom: 20px; }
        .info-card { background: #f9f9f9; padding: 20px; border-radius: 10px; margin-bottom: 20px; }
    </style>
</head>
<body>
    <div class="header">
        <h1>👤 {{ patient.nom }} {{ patient.prenom }}</h1>
    </div>
    <div class="container">
        <div class="info-card">
            <p><strong>Téléphone:</strong> {{ patient.telephone|default:"-" }}</p>
            <p><strong>Email:</strong> {{ patient.email|default:"-" }}</p>
            <p><strong>Adresse:</strong> {{ patient.adresse|default:"-" }}</p>
        </div>
        <a href="/patients/">← Retour</a>
        <a href="/patients/{{ patient.id }}/edit/">✏️ Modifier</a>
    </div>
</body>
</html>
EOF

# Template vide pour les autres vues
cat > core/templates/core/rendezvous_list.html << 'EOF'
<!DOCTYPE html>
<html><head><title>Rendez-vous</title></head><body><h1>📅 Rendez-vous</h1><a href="/">← Retour</a><p>Liste des rendez-vous à venir...</p></body></html>
EOF

cat > core/templates/core/radiographie_list.html << 'EOF'
<!DOCTYPE html>
<html><head><title>Radiographies</title></head><body><h1>🩻 Radiographies</h1><a href="/">← Retour</a><p>Liste des radiographies...</p></body></html>
EOF

cat > core/templates/core/radiographie_form.html << 'EOF'
<!DOCTYPE html>
<html><head><title>Ajouter radiographie</title></head><body><h1>➕ Ajouter radiographie</h1><form method="post" enctype="multipart/form-data">{% csrf_token %}{{ form.as_p }}<button type="submit">Enregistrer</button></form><a href="/radiographies/">← Retour</a></body></html>
EOF

cat > core/templates/core/search.html << 'EOF'
<!DOCTYPE html>
<html><head><title>Recherche</title></head><body><h1>🔍 Recherche</h1><form method="get">{{ form.as_p }}<button type="submit">Chercher</button></form><a href="/">← Retour</a></body></html>
EOF

echo "✅ Templates créés"

# 2. Vérifier et corriger views.py
cat > core/views.py << 'EOF'
from django.shortcuts import render, get_object_or_404, redirect
from django.contrib.auth.decorators import login_required
from django.contrib import messages
from django.apps import apps
from django.http import HttpResponse, Http404

# Récupérer les modèles
try:
    Patient = apps.get_model('core', 'Patient')
    RendezVous = apps.get_model('core', 'RendezVous')
    Radiographie = apps.get_model('core', 'Radiographie')
except:
    from .models import Patient, RendezVous, Radiographie

from .forms import RadiographieForm, RechercheForm, PatientForm, RendezVousForm

def dashboard(request):
    context = {
        'patients_count': Patient.objects.count() if Patient else 0,
        'rdv_count': RendezVous.objects.count() if RendezVous else 0,
        'radiographies_count': Radiographie.objects.count() if Radiographie else 0,
    }
    return render(request, 'core/dashboard.html', context)

def index(request):
    return dashboard(request)

@login_required
def patient_list(request):
    patients = Patient.objects.all().order_by('-id') if Patient else []
    return render(request, 'core/patient_list.html', {'patients': patients})

@login_required
def patient_detail(request, pk):
    patient = get_object_or_404(Patient, pk=pk)
    return render(request, 'core/patient_detail.html', {'patient': patient})

@login_required
def patient_create(request):
    if request.method == 'POST':
        form = PatientForm(request.POST)
        if form.is_valid():
            form.save()
            messages.success(request, 'Patient créé avec succès')
            return redirect('patient_list')
    else:
        form = PatientForm()
    return render(request, 'core/patient_form.html', {'form': form})

@login_required
def patient_edit(request, pk):
    patient = get_object_or_404(Patient, pk=pk)
    if request.method == 'POST':
        form = PatientForm(request.POST, instance=patient)
        if form.is_valid():
            form.save()
            messages.success(request, 'Patient modifié')
            return redirect('patient_detail', pk=pk)
    else:
        form = PatientForm(instance=patient)
    return render(request, 'core/patient_form.html', {'form': form})

@login_required
def rendezvous_list(request):
    rendezvous = RendezVous.objects.all().order_by('-date_rdv') if RendezVous else []
    return render(request, 'core/rendezvous_list.html', {'rendezvous': rendezvous})

@login_required
def rendezvous_create(request):
    if request.method == 'POST':
        form = RendezVousForm(request.POST)
        if form.is_valid():
            form.save()
            messages.success(request, 'Rendez-vous créé')
            return redirect('rendezvous_list')
    else:
        form = RendezVousForm()
    return render(request, 'core/rendezvous_form.html', {'form': form})

@login_required
def radiographie_list(request):
    radiographies = Radiographie.objects.all().order_by('-date_upload') if Radiographie else []
    return render(request, 'core/radiographie_list.html', {'radiographies': radiographies})

@login_required
def radiographie_create(request):
    if request.method == 'POST':
        form = RadiographieForm(request.POST, request.FILES)
        if form.is_valid():
            form.save()
            messages.success(request, 'Radiographie ajoutée')
            return redirect('radiographie_list')
    else:
        form = RadiographieForm()
    return render(request, 'core/radiographie_form.html', {'form': form})

@login_required
def radiographie_detail(request, pk):
    radiographie = get_object_or_404(Radiographie, pk=pk)
    return render(request, 'core/radiographie_detail.html', {'radiographie': radiographie})

def search(request):
    form = RechercheForm(request.GET)
    results = []
    if form.is_valid() and Patient:
        query = form.cleaned_data.get('query')
        if query:
            results = Patient.objects.filter(nom__icontains=query) | Patient.objects.filter(prenom__icontains=query)
    return render(request, 'core/search.html', {'form': form, 'results': results})
EOF

echo "✅ views.py mis à jour"

# 3. Redémarrer l'application
pkill -f "manage.py runserver.*8003" 2>/dev/null

echo ""
echo "=== REDÉMARRAGE ==="
nohup python3 manage.py runserver 0.0.0.0:8003 > /root/logs_apps/dentaire.log 2>&1 &

sleep 5

# 4. Tester
if curl -s http://127.0.0.1:8003 > /dev/null; then
    echo "✅ Clinique dentaire fonctionne sur port 8003"
else
    echo "❌ Problème persistant, voici l'erreur:"
    tail -20 /root/logs_apps/dentaire.log
fi

echo ""
echo "✅ Correction terminée"
