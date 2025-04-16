from transformers import AutoModelForSequenceClassification, AutoTokenizer, pipeline
import os

text = "Welcome to the project!"

model_path = os.path.join(os.getcwd(),"src/distilbert-base-uncased-finetuned-sst2")
print(model_path)
model = AutoModelForSequenceClassification.from_pretrained(model_path)
tokenizer = AutoTokenizer.from_pretrained(model_path)
classifier = pipeline(
    task="text-classification",
    model=model,
    tokenizer=tokenizer,
    device=-1,
    top_k=None,
)
print(type(classifier(text)[0][0]))
