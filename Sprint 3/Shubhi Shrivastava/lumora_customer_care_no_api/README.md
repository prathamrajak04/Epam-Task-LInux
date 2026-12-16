# Lumora Customer Care Chatbot (No API Key)

A very small, rule-based customer care chatbot built with Python and LangGraph.
It does not call an AI model, use an API key, or require internet access after
the Python packages have been installed.

## Run it

1. Install Python.
2. Open this folder in VS Code or a terminal.
3. Install the packages:

   pip install -r requirements.txt

4. Run:

   python main.py

5. Type `exit` to close the chatbot.

## What is included

- Python + LangGraph workflow
- Input guardrail (rejects blank questions and questions over 500 characters)
- Basic output guardrail (prevents an empty reply)
- `InMemorySaver` for in-memory conversation checkpointing
- `add_messages` to append messages to the conversation
- A fixed `thread_id` to keep the same conversation during the run

## Important limitation

This is a rule-based chatbot. It matches words in the user's question and
returns predefined answers. It does not understand or generate answers like an
LLM chatbot. To add new answers, edit the `support_bot()` function in
`main.py`.

The output guardrail here is intentionally basic; it only checks that the
reply is not empty. This is a small learning/demo project, not a production
customer-support system.
