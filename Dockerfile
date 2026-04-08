FROM node:25-trixie

RUN apt-get update && apt-get install -y octave

WORKDIR /workspace