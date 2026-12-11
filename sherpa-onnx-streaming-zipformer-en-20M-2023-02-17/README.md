# English Zipformer vocabulary

`bpe.vocab` is a text export of the SentencePiece tokenizer for the
[upstream English Zipformer model](https://huggingface.co/csukuangfj/sherpa-onnx-streaming-zipformer-en-20M-2023-02-17).
The ONNX model remains distributed by Sherpa, not this repository.

The vocabulary was generated from the original training repository's
[`bpe.model`](https://huggingface.co/desh2608/icefall-asr-librispeech-pruned-transducer-stateless7-streaming-small/tree/be162ecc09bade73063a671fad9d18220149d25b/data/lang_bpe_500)
using SentencePiece, equivalent to Sherpa's
[export script](https://github.com/k2-fsa/sherpa-onnx/blob/master/scripts/export_bpe_vocab.py).
The source model is Apache-2.0 licensed. Its SHA-256 is
`c53433de083c4a6ad12d034550ef22de68cec62c4f58932a7b6b8b2f1e743fa5`.
The 500 exported pieces were checked against the upstream `tokens.txt`.

Sherpa uses this vocabulary to tokenize hotwords for contextual biasing; it
must be paired with this exact English model, not an arbitrary replacement.
