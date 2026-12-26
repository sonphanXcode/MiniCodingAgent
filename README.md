# MiniCodingAgent
Study building a mini coding agent

## Groq setup

Install dependencies:

```bash
python3 -m venv venv
source venv/bin/activate
pip install -r requirements.txt
```

Set a Groq API key and optionally choose a model:

```bash
export GROQ_API_KEY="your-groq-api-key"
export GROQ_MODEL="qwen/qwen3.8-27b"
python main.py
```

`GROQ_MODEL` is optional and defaults to `qwen/qwen3.8-27b`.
