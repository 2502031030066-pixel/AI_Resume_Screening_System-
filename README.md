# Resume Screening Desk – AI Resume Screening System

Analyze resumes and match candidates with a job description using **NLP + ML**.
Built for the IBM SkillsBuild | BharatCares Winter Training Program (ML, NLP, AI).

## What it does
1. Recruiter pastes a **job description** and uploads **resumes** (PDF / DOCX / TXT).
2. Backend extracts text, then pulls out **name, email, phone, skills, years of experience, education**.
3. Each resume gets a **0–100 match score** and a ranking, with matched / missing skills.
4. Frontend shows ranked candidates, score breakdown, filters, and **CSV export**.

## Scoring (explainable)
| Component | Weight | Technique |
|---|---|---|
| Text similarity | 35% | TF-IDF (uni+bigrams) + cosine similarity |
| Skill match | 40% | Taxonomy-based skill extraction (regex NLP) vs. required skills |
| Experience | 15% | Years found in resume vs. years asked in JD |
| Education | 10% | Degree level found vs. level asked in JD |

**ML model:** a TF-IDF + Logistic Regression classifier predicts each candidate's
*domain* (Data Science, Web Dev, DevOps, ...). It is trained at start-up on synthetic
resumes generated from the skill taxonomy, so no dataset download is needed.
(`/api/health` shows its hold-out accuracy.) Replace it with a real labelled resume dataset
(e.g. Kaggle "Resume Dataset") for production use.

## Project structure
```
resume-screening/
├── backend/
│   ├── requirements.txt
│   └── app/
│       ├── main.py         # FastAPI routes + serves the frontend
│       ├── nlp.py          # parsing, extraction, TF-IDF scoring
│       ├── classifier.py   # ML domain classifier
│       └── skills.py       # skill taxonomy
├── frontend/index.html     # single-page UI (no build step)
├── sample_data/            # 5 sample resume PDFs + job_description.txt
└── run.sh
```

## Run
```bash
cd backend
python -m venv venv && source venv/bin/activate     # Windows: venv\Scripts\activate
pip install -r requirements.txt
uvicorn app.main:app --reload --port 8000
```
Open **http://localhost:8000**. Click *Use sample job description*, then upload the PDFs from `sample_data/`.

## API
- `GET  /api/health`
- `POST /api/analyze-job`  – form: `job_description`
- `POST /api/screen`       – form: `job_description`, `job_title`, `required_skills` (comma list, optional), `files[]`
Interactive docs: http://localhost:8000/docs

## Limitations
- Scanned/image-only PDFs have no text and are rejected (add OCR e.g. Tesseract to support them).
- Skill extraction only knows skills in `skills.py`; extend the dictionary for other fields.
- Automated scores should assist, not replace, human review of candidates.

## Ideas to extend
Sentence-transformer embeddings for semantic matching, a database (SQLite/Postgres) to save
screenings, user login, OCR support, bias checks (hide name/gender-related fields).
