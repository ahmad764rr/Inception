# Node.js Docker Test App

This is a simple Node.js app to test your Dockerfile.

## Usage

1. Build the Docker image:
   docker build -t node-docker-test .

2. Run the container:
   docker run -p 3000:3000 node-docker-test

3. Visit http://localhost:3000 to see the app running.
