# Stage 1: Build the application and its dependencies
# Use a lightweight, specific Node.js image for building
FROM node:22-alpine AS builder

# Set the working directory
WORKDIR /app

# Copy package.json and package-lock.json first to leverage layer caching
# This step is only re-run if package*.json changes
COPY package*.json ./

# Install dependencies, including devDependencies
RUN npm install

# Copy the rest of the application source code
COPY . .


# Stage 2: Create a minimal production image
# Use a very small base image, only with what's needed for runtime
FROM node:22-alpine AS final

# Maintainer Information
LABEL maintainer="mustafafarag.work@gmail.com"

# Set the working directory
WORKDIR /app

# Copy only the installed dependencies from the builder stage
# This ensures a clean, small final image without build tools or dev dependencies
COPY --from=builder /app/node_modules ./node_modules

# Copy the application source code from the builder stage
COPY --from=builder /app .

# Expose the application port
EXPOSE 5000

# Set a non-root user for security best practices
USER node

# Command to start the application
CMD ["npm", "start"]


# Healthcheck for Docker
HEALTHCHECK --interval=30s --timeout=3s --start-period=30s --retries=3 \
  CMD curl -fsS --max-time 2 http://127.0.0.1:5000/health || exit 1

