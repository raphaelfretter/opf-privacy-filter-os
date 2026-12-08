FROM registry.access.redhat.com/ubi9/python-314:latest as builder

WORKDIR /build

USER root

RUN dnf install -y git && dnf clean all

# Clone the official OpenAI privacy-filter repo
RUN git clone --depth 1 https://github.com/openai/privacy-filter.git .

# Install dependencies into a venv (CPU-only torch to keep the image small).
RUN python3 -m venv /opt/opf-venv && \
    /opt/opf-venv/bin/pip install --no-cache-dir torch --index-url https://download.pytorch.org/whl/cpu && \
    /opt/opf-venv/bin/pip install --no-cache-dir . && \
    /opt/opf-venv/bin/pip install --no-cache-dir fastapi "uvicorn[standard]"

# Download the model at build time so it's baked into the final image.
RUN /opt/opf-venv/bin/python -c "from opf._api import resolve_checkpoint_path; resolve_checkpoint_path(None)"

# --- Final stage ---
FROM registry.access.redhat.com/ubi10/python-314-minimal:latest

# Copy the venv and the baked-in model from the builder
COPY --from=builder /opt/opf-venv /opt/opf-venv
COPY --from=builder /opt/app-root/src/.opf /opt/opf-checkpoint

# Copy the project source
COPY --from=builder /build /app

# Copy our server file
COPY server.py .

# Use the venv's interpreter and binaries
ENV PATH="/opt/opf-venv/bin:$PATH"

# Point the app at the baked-in checkpoint (avoids re-downloading at runtime)
ENV OPF_CHECKPOINT=/opt/opf-checkpoint/privacy_filter
ENV OPF_DEVICE=cpu
ENV OPF_OUTPUT_MODE=typed

EXPOSE 8000

CMD ["uvicorn", "server:app", "--host", "0.0.0.0", "--port", "8000", "--log-level", "info"]
