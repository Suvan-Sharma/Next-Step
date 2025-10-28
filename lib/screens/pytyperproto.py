from pynput import keyboard
import time
import google.generativeai as genai
import os
import sys
import re
import string

genai.configure(api_key="AIzaSyC147SrNpvk5ycwDRUmid9B8c66bbjV5w4")

class Typer:
    def __init__(self, prompt):
        self.prompt = prompt
        self.model = genai.GenerativeModel('gemini-2.5-flash')
        self.kb = keyboard.Controller()

    def get_response(self):
        response = self.model.generate_content(self.prompt)
        return response.text

    def get_prompt(self):
        self.prompt = input("Give prompt for AI: ")
        self.prompt += "Respond shortly, less than 200 words be concise. No em-dashes or semi colons and reduce transition words or advanced vocab. respond with what a human would believe."

    def type(self, text):
        text = self.remove_special_chars(text)
        for ch in text:
            if ch == "*" and text[text.index(ch):text.index(ch)+6] == "*wait*":
                self.kb.type("***")
                time.sleep(2)
                continue
            self.kb.type(ch)
            time.sleep(0.005)

    def manual_or_ai(self):
        choice = input("AI or Text (a/t): ")
        if choice.lower() == 'a':
            self.get_prompt()
            response = self.get_response()
            print("AI Response:", response)
            if input("Type this? (y/n): ").lower() == 'y':
                time.sleep(5)
                self.type(response)
        elif choice.lower() == 't':
            user_text = input("Enter your text: ")
            time.sleep(5)
            self.type(user_text)

    def remove_special_chars(text):
        pattern = r'[^\w\s' + re.escape(string.punctuation) + r']'
        cleaned_text = re.sub(pattern,'',text)
        return cleaned_text

if __name__ == "__main__":
    typer = Typer("")
    while True:
        typer.manual_or_ai()
        if input("Continue? (y/n): ").lower() != 'y':
            break
    sys.exit()
