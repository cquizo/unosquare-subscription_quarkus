# Subscription Netty Application - Docker Setup

This is a Netty-based subscription management system with MySQL database, containerized for Docker Desktop.

## Prerequisites

- Docker Desktop installed and running
- At least 2GB of available RAM for containers

## Quick Start

1. **Clone and navigate to the project directory:**
   ```bash
   cd /path/to/subscription_netty
   ```

2. **Build and run with Docker Compose:**
   ```bash
   docker-compose up --build
   ```

3. **Access the application:**
   - Application: http://localhost:8080
   - MySQL Database: localhost:3306

## Available API Endpoints

- `GET /users` - Get all users
- `GET /users/{id}` - Get user by ID
- `GET /courses` - Get all courses
- `GET /courses/{id}` - Get course by ID
- `GET /subscriptions` - Get all subscriptions
- `GET /subscriptions/{id}` - Get subscription by ID
- `GET /users/{id}/subscriptions` - Get user subscriptions

## Test the Application

After startup, test with curl:

```bash
# Get all users
curl http://localhost:8080/users

# Get all courses
curl http://localhost:8080/courses

# Get all subscriptions
curl http://localhost:8080/subscriptions
```

## Docker Services

- **app**: Netty application (port 8080)
- **mysql**: MySQL 8.0 database (port 3306)

## Environment Variables

The application supports the following environment variables:

- `DB_HOST` - Database host (default: mysql)
- `DB_PORT` - Database port (default: 3306)
- `DB_NAME` - Database name (default: subscription)
- `DB_USERNAME` - Database username (default: my_user)
- `DB_PASSWORD` - Database password (default: secret)

## Stopping the Application

```bash
docker-compose down
```

## Database Access

Default database credentials:
- Host: localhost:3306
- Database: subscription
- Username: my_user
- Password: secret
- Root Password: rootpassword

## Sample Data

The database is initialized with sample data including:
- 3 users (John Doe, Jane Smith, Bob Wilson)
- 3 courses (Java Programming, Database Design, Web Development)
- 4 subscriptions connecting users to courses
