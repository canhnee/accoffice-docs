"""Single-worker E5 inference. Bind only to loopback on the Docker host."""
from http.server import BaseHTTPRequestHandler, HTTPServer
import json
import numpy as np
import onnxruntime as ort
from tokenizers import Tokenizer

tokenizer = Tokenizer.from_file("tokenizer.json")
tokenizer.enable_truncation(max_length=512)
options = ort.SessionOptions()
options.intra_op_num_threads = 2
model = ort.InferenceSession("model.onnx", options, providers=["CPUExecutionProvider"])


class Handler(BaseHTTPRequestHandler):
    def log_message(self, *args):
        pass

    def do_POST(self):
        if self.path != "/v1/embeddings":
            return self.send_error(404)
        try:
            length = int(self.headers.get("Content-Length", "0"))
            if not 0 < length <= 131072:
                return self.send_error(413)
            req = json.loads(self.rfile.read(length))
            if not isinstance(req, dict) or req.get("model") != "multilingual-e5-small":
                return self.send_error(400)
            text = req["input"]
            if not isinstance(text, str) or not text.strip():
                return self.send_error(400)
            tokens = tokenizer.encode(text)
            inputs = {"input_ids": tokens.ids, "attention_mask": tokens.attention_mask,
                      "token_type_ids": tokens.type_ids}
            feeds = {i.name: np.array([inputs[i.name]], dtype=np.int64) for i in model.get_inputs()}
            vector = model.run(None, feeds)[0][0].mean(axis=0)
            vector /= max(float(np.linalg.norm(vector)), 1e-12)
            response = json.dumps({"data": [{"embedding": vector.tolist()}]}, allow_nan=False).encode()
        except (ValueError, KeyError, TypeError):
            return self.send_error(400)
        self.send_response(200)
        self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(response)))
        self.end_headers()
        self.wfile.write(response)


if __name__ == "__main__":
    HTTPServer(("0.0.0.0", 8080), Handler).serve_forever()
