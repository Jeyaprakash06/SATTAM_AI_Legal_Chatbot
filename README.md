# SATTAM_AI_Legal_Chatbot

SATTAM AI is an Indian legal assistant project with:
- A FastAPI backend for legal Q&A, document upload/analysis, term explanations, chat history, and transcript export.
- A Flutter frontend app for chatting, uploading legal documents, and viewing multilingual responses.

## Project Structure

```text
legal_ai_backend/   # FastAPI backend, RAG, MongoDB, Pinecone integration
legal_chatbot/      # Flutter frontend (Android/iOS/Web/Desktop)
```

## Features

- Legal chat assistant focused on Indian law
- Upload and analyze legal documents (PDF, DOCX, images)
- Multilingual support (English, Tamil, Hindi, Telugu, Malayalam, Kannada)
- Session-based chat history
- Legal term explanation endpoint
- Export chat transcript as TXT or PDF

## Tech Stack

- Backend: FastAPI, LangChain, Groq-compatible OpenAI client, Pinecone, MongoDB
- Frontend: Flutter, Riverpod, Dio
- OCR and document parsing: PyMuPDF, Tesseract OCR, python-docx

## Prerequisites

- Python 3.10+
- Flutter SDK (matching Dart 3.x)
- MongoDB running locally or remotely
- Pinecone account/index
- Groq API key
- Tesseract OCR installed (Windows path currently expected in backend code)

## Backend Setup

```bash
cd legal_ai_backend
python -m venv .venv
.venv\Scripts\activate
pip install -r requirements.txt
python scripts/download_fonts.py
```

Create a `.env` file in `legal_ai_backend/`:

```env
MONGO_URI=mongodb://localhost:27017/
PINECONE_API_KEY=your_pinecone_api_key
PINECONE_INDEX_NAME=sattam-law
GROQ_API_KEY=your_groq_api_key
```

Run backend:

```bash
uvicorn app.main:app --reload
```

Default backend URL: `http://127.0.0.1:8000`

## Frontend Setup

Update API base URL in:
- `legal_chatbot/lib/core/constants.dart`

Then run:

```bash
cd legal_chatbot
flutter pub get
flutter run
```

## API Routes (Backend)

- `GET /` health check
- `POST /chat/ask`
- `GET /chat/history/{session_id}`
- `GET /chat/sessions/{user_id}`
- `GET /chat/explain`
- `DELETE /chat/session/{session_id}`
- `GET /chat/export/{session_id}?format=txt|pdf`
- `POST /documents/upload`

## Notes

- Keep secrets in `.env`; do not commit them.
- For production, tighten CORS and secure credentials/tokens.

