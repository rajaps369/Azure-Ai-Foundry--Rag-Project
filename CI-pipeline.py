# python submit_pipeline.py
from azure.ai.ml import MLClient, load_component
from azure.ai.ml.entities import PipelineJob

# 1. Connect to ML Workspace (using credentials from Terraform/DevOps)
ml_client = MLClient.from_config()

# 2. Load the component
rag_component = load_component(source="./rag_indexing_component.yaml")

# 3. Define the pipeline job
@pipeline()
def indexing_pipeline(corpus_data):
    index_job = rag_component(corpus_url=corpus_data)
    # Register the output (FAISS index) as a registered model/artifact in Azure ML Registry
    ml_client.models.register(
        name="telecom-rag-index",
        version="new",
        path=index_job.outputs.faiss_index,
        type="uri_folder"
    )
    return index_job

# 4. Create and submit the pipeline
pipeline_job = indexing_pipeline(corpus_data="azureml://datastores/workspaceblobstore/paths/telecom-data/")
ml_client.jobs.create_or_update(pipeline_job)
