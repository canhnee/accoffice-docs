FROM python:3.11-slim
WORKDIR /app
RUN pip install --no-cache-dir onnxruntime==1.22.1 tokenizers==0.21.4 numpy==2.2.6
ARG REVISION=761b726dd34fb83930e26aab4e9ac3899aa1fa78
RUN python -c "from urllib.request import urlretrieve; base='https://huggingface.co/Xenova/multilingual-e5-small/resolve/${REVISION}/'; urlretrieve(base+'tokenizer.json','tokenizer.json'); urlretrieve(base+'onnx/model_quantized.onnx','model.onnx')"
COPY server.py .
USER 65534
CMD ["python", "-u", "server.py"]
