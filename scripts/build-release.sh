#!/usr/bin/env bash
set -euo pipefail

if [[ $# != 3 ]]; then
  echo "Usage: bash scripts/build-release.sh OUTPUT_DIRECTORY OWNER/REPOSITORY TAG" >&2
  exit 2
fi

root="$(cd "$(dirname "$0")/.." && pwd)"
mkdir -p "$1"
output="$(cd "$1" && pwd)"
repository="$2"
tag="$3"
if [[ ! "$repository" =~ ^[A-Za-z0-9_.-]+/[A-Za-z0-9_.-]+$ || ! "$tag" =~ ^v[0-9][A-Za-z0-9._-]*$ ]]; then
  echo "Expected OWNER/REPOSITORY and a release tag beginning with v and a digit" >&2
  exit 2
fi

nl="$root/sherpa-onnx-streaming-zipformer-nl-25M-2026-11-29"
en="$root/sherpa-onnx-streaming-zipformer-en-20M-2023-02-17"
archive="sherpa-onnx-streaming-zipformer-nl-25M-2026-11-29-int8.tar.bz2"
en_vocab="sherpa-onnx-streaming-zipformer-en-20M-2023-02-17.bpe.vocab"
nl_vocab="sherpa-onnx-streaming-zipformer-nl-25M-2026-11-29.bpe.vocab"

for file in "$nl/encoder.int8.onnx" "$nl/decoder.int8.onnx" \
  "$nl/joiner.int8.onnx" "$nl/tokens.txt" "$nl/bpe.vocab" "$en/bpe.vocab"; do
  if [[ ! -s "$file" ]] || head -c 100 "$file" | grep -q '^version https://git-lfs.github.com/spec/v1'; then
    echo "Missing, empty, or unhydrated Git LFS file: $file" >&2
    exit 1
  fi
done

if ! diff -u \
  <(awk '{print $1}' "$nl/tokens.txt" | grep -v '^#' | LC_ALL=C sort) \
  <(cut -f 1 "$nl/bpe.vocab" | LC_ALL=C sort); then
  echo "Dutch vocabulary pieces do not match the model tokens" >&2
  exit 1
fi
if [[ "$(sha256sum "$en/bpe.vocab" | cut -d ' ' -f 1)" != "f191a4935f668fa8cd8e607bcd378404f948321cd3134a5ea13d324ba921673d" ]]; then
  echo "English vocabulary differs from the verified upstream tokenizer" >&2
  exit 1
fi

COPYFILE_DISABLE=1 tar --format=ustar -C "$nl" -cjf "$output/$archive" \
  encoder.int8.onnx decoder.int8.onnx joiner.int8.onnx tokens.txt
cp "$en/bpe.vocab" "$output/$en_vocab"
cp "$nl/bpe.vocab" "$output/$nl_vocab"
(cd "$output" && sha256sum "$archive" "$en_vocab" "$nl_vocab" > SHA256SUMS)

size() { wc -c < "$output/$1" | tr -d '[:space:]'; }
hash() { sha256sum "$output/$1" | cut -d ' ' -f 1; }
base="https://github.com/$repository/releases/download/$tag"
jq -n \
  --arg version "${tag#v}" \
  --arg nl_url "$base/$archive" --argjson nl_size "$(size "$archive")" --arg nl_hash "$(hash "$archive")" \
  --arg en_vocab_url "$base/$en_vocab" --argjson en_vocab_size "$(size "$en_vocab")" --arg en_vocab_hash "$(hash "$en_vocab")" \
  --arg nl_vocab_url "$base/$nl_vocab" --argjson nl_vocab_size "$(size "$nl_vocab")" --arg nl_vocab_hash "$(hash "$nl_vocab")" \
  '{
    schema_version: 2,
    models: [
      {
        id: "sherpa-stock-en", name: "English (Upstream Sherpa)", version: "1.0.0",
        urls: ["https://github.com/k2-fsa/sherpa-onnx/releases/download/asr-models/sherpa-onnx-streaming-zipformer-en-20M-2023-02-17.tar.bz2"],
        size_bytes: 127887156, sha256: "9c559283e8498d3fe95913c79ca1cb454bb26281ac2b102b41306c7d752765d9",
        vocabulary: {urls: [$en_vocab_url], size_bytes: $en_vocab_size, sha256: $en_vocab_hash}
      },
      {
        id: "jacky-nl-stt", name: "Dutch (Jacky model)", version: $version,
        urls: [$nl_url], size_bytes: $nl_size, sha256: $nl_hash,
        vocabulary: {urls: [$nl_vocab_url], size_bytes: $nl_vocab_size, sha256: $nl_vocab_hash}
      }
    ]
  }' > "$output/manifest.json"
