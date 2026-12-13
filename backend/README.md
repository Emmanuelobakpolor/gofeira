# GOFEIRA Backend

Django + Django REST Framework.

## Setup
```
python -m venv .venv
.venv\Scripts\activate
pip install -r requirements.txt
copy .env.example .env
python manage.py migrate
python manage.py createsuperuser
python manage.py runserver
```
- Health check: http://localhost:8000/api/health/
- Admin: http://localhost:8000/admin/
