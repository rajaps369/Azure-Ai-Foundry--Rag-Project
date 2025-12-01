import os
import argparse
from datasets import load_dataset
from sentence_transformers import SentenceTransformer
from langchain_community.vectorstores import FAISS # Using a simple local vector store for demonstration
from langchain.text_splitter import RecursiveCharacterTextSplitter
import mlflow

# Parse arguments passed from the Azure ML Pipeline
parser = argparse.ArgumentParser()
parser.add_argument("--output_path", type=str, help="Path to save the FAISS index")
args = parser.parse_args()

# 1. Load Data
DATASET_URL = "talkmap/telecom-conversation-corpus"
dataset = load_dataset(DATASET_URL, split="train")
documents = [f"{item['user_query']}\n{item['agent_response']}" for item in dataset]

# 2. Split Text
text_splitter = RecursiveCharacterTextSplitter(chunk_size=1000, chunk_overlap=200)
chunks = text_splitter.create_documents(documents)

# 3. Embed and Index
model_name = 'all-MiniLM-L6-v2'
model = SentenceTransformer(model_name)
embeddings = model.encode([chunk.page_content for chunk in chunks])

# Create FAISS Index
vector_store = FAISS.from_documents(chunks, model)

# 4. Save Index and Register Artifact
os.makedirs(args.output_path, exist_ok=True)
index_save_path = os.path.join(args.output_path, "faiss_index")
vector_store.save_local(index_save_path)

# MLflow Tracking: Log the index artifact
mlflow.log_artifact(local_path=index_save_path, artifact_path="rag_index")
print(f"FAISS index saved and logged to {index_save_path}")