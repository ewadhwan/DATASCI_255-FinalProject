#set up argument to hold working directory
ARG APP_DIR=/mlapi
ENV BUILDX_NO_DEFAULT_ATTESTATIONS=1
#use python 3.11 slim as base image because lightweight and project requires python 3.11
#create the virtual environment
FROM python:3.11-slim AS venv
ARG APP_DIR
#install curl and poetry - ensure scipy, numpy, and sci-kit learn are not being built from the source
RUN apt-get update \
    && apt-get install -y \
         curl \
         build-essential \
         libffi-dev \
    && rm -rf /var/lib/apt/lists/*

ENV POETRY_VERSION=2.0.1
RUN curl -sSL https://install.python-poetry.org | python3 -
ENV PATH /root/.local/bin:$PATH
#copy the poetry lock file and the lab 4 directory
WORKDIR ${APP_DIR}
COPY pyproject.toml poetry.lock ./
COPY . ./
#create a virtual environment. Create hard copies of libraries instead of links
RUN python -m venv --copies ${APP_DIR}/venv
RUN . ${APP_DIR}/venv/bin/activate && poetry install --without dev

#beginning of runtime image
FROM python:3.11-slim AS prod
ARG APP_DIR
#copy the virtual environment over from the base image
COPY --from=venv ${APP_DIR}/venv ${APP_DIR}/venv/
ENV PATH ${APP_DIR}/venv/bin:$PATH
WORKDIR ${APP_DIR}
COPY ./src ./
CMD ["python", "-m", "uvicorn", "src.main:app", "--host", "0.0.0.0", "--port", "8080"]

