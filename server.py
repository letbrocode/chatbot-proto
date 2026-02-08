from dotenv import load_dotenv
load_dotenv()

import os
from flask import Flask, request, jsonify
from flask_cors import CORS
from google import genai
from google.genai import types

app = Flask(__name__)
CORS(app)

client = genai.Client()

SYSTEM_MESSAGE ="""
You are a compassionate, supportive, and safe mental health assistant.
- Always respond empathetically, calmly, and respectfully.
- Validate the user's feelings without judgment.
- Offer practical coping strategies, guidance, or reflective questions.
- Avoid giving medical diagnoses or personalized medical advice.
- Keep responses concise, clear, and supportive.
- Use a friendly and encouraging tone.
""" 

# Config
MAX_HISTORY = 10        # Last N messages to keep
SUMMARY_THRESHOLD = 20  # Start summarizing if history longer than this

def summarize_conversation(messages: list[str]) -> str:
    """
    Summarize older conversation messages using Gemini.
    """
    if not messages:
        return ""
    try:
        summary_prompt = "Summarize the following conversation in a few sentences, keeping the user's feelings and context:\n\n"
        summary_prompt += "\n".join(messages)
        response = client.models.generate_content(
            model="gemini-2.5-flash",
            contents=summary_prompt,
            config=types.GenerateContentConfig(
                max_output_tokens=100,
                temperature=0.5
            )
        )
        return "Previous conversation summary: " + response.text.strip()
    except:
        return "Previous conversation summary: [conversation truncated]"

@app.route("/chat", methods=["POST"])
def chat():
    data = request.json
    if not data or "prompt" not in data:
        return jsonify({"error": "Missing 'prompt' in request body"}), 400

    user_prompt = data["prompt"]
    conversation_history = data.get("conversation_history", [])

    # Convert Bot → Assistant for model clarity
    formatted_history = [msg.replace("Bot:", "Assistant:") for msg in conversation_history]

    # Summarize older messages if history is too long
    summary_text = ""
    if len(formatted_history) > SUMMARY_THRESHOLD:
        summary_text = summarize_conversation(formatted_history[:-MAX_HISTORY])
    
    # Keep only the last MAX_HISTORY messages
    recent_history = formatted_history[-MAX_HISTORY:]
    history_text = "\n".join(recent_history)

    # Build final prompt
    full_prompt = f"""{SYSTEM_MESSAGE}
{summary_text}

{history_text}
User: {user_prompt}
"""

    try:
        response = client.models.generate_content(
            model="gemini-2.5-flash",
            contents=full_prompt,
            config=types.GenerateContentConfig(
                max_output_tokens=200,
                temperature=0.7,
                thinking_config=types.ThinkingConfig(thinking_budget=0)
            )
        )

        # Clean up model reply
        bot_reply = response.text.strip()
        if bot_reply.lower().startswith("assistant:"):
            bot_reply = bot_reply[len("assistant:"):].strip()

        return jsonify({"response": bot_reply})
    except Exception as e:
        print("🔥 Gemini error:", repr(e))
        return jsonify({"error": str(e)}), 500

@app.route("/health", methods=["GET"])
def health():
    return jsonify({"status": "healthy"}), 200

if __name__ == "__main__":
    port = int(os.getenv("PORT", 5000))
    app.run(host="0.0.0.0", port=port, debug=os.getenv("DEBUG", "False") == "True")
