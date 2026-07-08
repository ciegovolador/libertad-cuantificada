# Coq Dockerfile for "La libertad como acoplamiento" Formalization

# Use official Coq image with MathComp and Coquelicot pre-installed
FROM coqorg/coq:8.17-ocaml-4.14-flambda

# Install system dependencies
RUN apt-get update && apt-get install -y \
    git \
    make \
    curl \
    wget \
    unzip \
    python3 \
    python3-pip \
    && rm -rf /var/lib/apt/lists/*

# Install opam packages (MathComp, Coquelicot, dune)
# Using the system opam from the base image
RUN opam update && \
    opam install -y \
    coq-mathcomp-algebra \
    coq-mathcomp-field \
    coq-coquelicot \
    dune \
    && opam clean -a

# Set up working directory
WORKDIR /workspace

# Copy project files
COPY . .

# Build the project
RUN dune build

# Default command
CMD ["dune", "runtest"]

# --- Multi-stage for smaller runtime image ---
# FROM scratch AS runtime
# COPY --from=build /workspace/_build/default/tests/ /tests/
# ENTRYPOINT ["/tests/runtest"]