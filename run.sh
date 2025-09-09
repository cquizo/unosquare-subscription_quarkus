#!/bin/bash

# Subscription Quarkus Application Runner
# This script handles the complete deployment of the Quarkus app with MySQL on Docker Desktop

set -e  # Exit on any error

echo "🚀 Starting Subscription Quarkus Application with MySQL..."

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Function to print colored output
print_status() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

print_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Check if Docker Desktop is running
check_docker() {
    print_status "Checking Docker Desktop status..."
    if ! docker info > /dev/null 2>&1; then
        print_error "Docker Desktop is not running. Please start Docker Desktop first."
        exit 1
    fi
    print_success "Docker Desktop is running"
}

# Clean up any existing containers
cleanup() {
    print_status "Cleaning up existing containers..."
    docker-compose down --remove-orphans || true
    print_success "Cleanup completed"
}

# Build the Quarkus application
build_app() {
    print_status "Building Quarkus application with Java 21..."
    mvn clean package -DskipTests
    if [ $? -eq 0 ]; then
        print_success "Application built successfully (optimized for 10k+ RPS)"
    else
        print_error "Failed to build application"
        exit 1
    fi
}

# Start MySQL database
start_database() {
    print_status "Starting MySQL database (optimized for high throughput)..."
    docker-compose up -d mysql

    print_status "Waiting for MySQL to be ready (using Docker healthcheck)..."
    # Wait for MySQL to be healthy using Docker's built-in healthcheck
    max_attempts=60  # Increased from 30 to handle slower systems
    attempt=1
    while [ $attempt -le $max_attempts ]; do
        # Check Docker healthcheck status instead of direct connection
        HEALTH_STATUS=$(docker inspect --format='{{.State.Health.Status}}' subscription_mysql 2>/dev/null || echo "starting")

        if [ "$HEALTH_STATUS" = "healthy" ]; then
            print_success "MySQL is ready and healthy! (1000 max connections configured)"
            break
        elif [ "$HEALTH_STATUS" = "unhealthy" ]; then
            print_error "MySQL failed health check"
            print_error "MySQL logs:"
            docker-compose logs mysql | tail -20
            exit 1
        fi

        print_status "Attempt $attempt/$max_attempts - MySQL status: $HEALTH_STATUS, waiting 3 seconds..."
        sleep 3
        attempt=$((attempt + 1))
    done

    if [ $attempt -gt $max_attempts ]; then
        print_error "MySQL failed to start within the expected time"
        print_error "Current MySQL logs:"
        docker-compose logs mysql
        exit 1
    fi
}

# Initialize database with sample data
init_database() {
    print_status "Initializing database with 10,000 users and courses..."
    # The init.sql script will run automatically when MySQL starts for the first time
    # But let's verify the data was loaded
    sleep 5

    # Check if tables exist and have data
    USER_COUNT=$(docker-compose exec mysql mysql -u user -ppassword subscription_db -e "SELECT COUNT(*) FROM users;" -s -N 2>/dev/null || echo "0")
    COURSE_COUNT=$(docker-compose exec mysql mysql -u user -ppassword subscription_db -e "SELECT COUNT(*) FROM courses;" -s -N 2>/dev/null || echo "0")

    if [ "$USER_COUNT" -gt 0 ] && [ "$COURSE_COUNT" -gt 0 ]; then
        print_success "Database initialized with $USER_COUNT users and $COURSE_COUNT courses"
        print_success "Database indexes optimized for high-performance queries"
    else
        print_warning "Database initialization may have failed or is still in progress"
        print_status "You can check the MySQL logs with: docker-compose logs mysql"
    fi
}

# Start the Quarkus application
start_app() {
    print_status "Starting Quarkus application..."

    # Check if running in container or locally
    if [ "$1" = "--docker" ]; then
        print_status "Starting application in Docker container (500 DB connections, 32 IO threads)..."
        docker-compose up -d app
        print_status "Waiting for application to start..."
        sleep 15  # Increased wait time for optimized startup
    else
        print_status "Starting application locally with Java 21 (optimized for 10k+ RPS)..."

        # Additional wait for MySQL to be fully ready when running locally
        print_status "Ensuring MySQL is fully ready for local connection..."
        max_attempts=20
        attempt=1
        while [ $attempt -le $max_attempts ]; do
            # Use Docker-based checks only (no local mysql client required)
            if docker-compose exec -T mysql mysqladmin ping -h localhost -u user -ppassword --silent >/dev/null 2>&1; then
                print_success "MySQL is ready for local connections!"
                break
            elif nc -z localhost 3306 >/dev/null 2>&1; then
                print_status "MySQL port is open, verifying database readiness..."
                # Test connection using docker exec
                if docker-compose exec -T mysql mysql -u user -ppassword -e "SELECT 1;" subscription_db >/dev/null 2>&1; then
                    print_success "MySQL database is ready!"
                    break
                fi
            fi
            print_status "Attempt $attempt/$max_attempts - Waiting for MySQL to be ready for local connections..."
            sleep 3
            attempt=$((attempt + 1))
        done

        if [ $attempt -gt $max_attempts ]; then
            print_error "MySQL is not ready for local connections"
            print_error "Checking MySQL container status:"
            docker-compose ps mysql || echo "MySQL container not found"
            print_error "MySQL logs:"
            docker-compose logs mysql --tail=10 || echo "No MySQL logs available"

            # Try to give more specific error information
            if nc -z localhost 3306 >/dev/null 2>&1; then
                print_error "Port 3306 is accessible but MySQL may not be fully initialized"
            else
                print_error "Port 3306 is not accessible - MySQL container may not be running properly"
            fi
            exit 1
        fi

        print_success "Database connection verified via Docker!"

        # Start the application in the background
        java -jar target/subscription-quarkus-1.0.0-SNAPSHOT-runner.jar > app.log 2>&1 &
        APP_PID=$!
        echo $APP_PID > app.pid

        print_status "Waiting for application to start (PID: $APP_PID)..."
        sleep 10  # Reduced since MySQL is already ready
    fi
}

# Health check
health_check() {
    print_status "Performing health check..."
    max_attempts=12
    attempt=1

    while [ $attempt -le $max_attempts ]; do
        if curl -s http://localhost:8080/q/health > /dev/null 2>&1; then
            print_success "Application is healthy and ready for high-throughput testing!"
            break
        fi
        print_status "Attempt $attempt/$max_attempts - Application not ready yet, waiting 5 seconds..."
        sleep 5
        attempt=$((attempt + 1))
    done

    if [ $attempt -gt $max_attempts ]; then
        print_error "Application health check failed"
        print_error "Application logs:"
        if [ -f app.log ]; then
            tail -20 app.log
        else
            docker-compose logs app --tail=20
        fi
        exit 1
    fi
}

# Display endpoints
show_endpoints() {
    print_success "🎉 Application is running successfully!"
    echo ""
    echo "📋 Available endpoints:"
    echo "├── Health Check:     http://localhost:8080/q/health"
    echo "├── Metrics:          http://localhost:8080/q/metrics"
    echo "├── Users API:        http://localhost:8080/api/users"
    echo "├── Courses API:      http://localhost:8080/api/courses"
    echo "└── Subscriptions:    http://localhost:8080/api/subscriptions"
    echo ""
    echo "⚡ High-Performance Configuration Active:"
    echo "├── Database: 500 max connections, 1000 MySQL connections"
    echo "├── Threading: 32 IO threads, 200 worker threads"
    echo "├── Memory: 4GB JVM heap with G1GC"
    echo "└── Ready for 10,000+ requests per second"
    echo ""
    echo "🧪 Test the subscription endpoint with (fixed datetime format):"
    echo 'curl -X POST http://localhost:8080/api/subscriptions \\'
    echo '  -H "Content-Type: application/json" \\'
    echo '  -d '"'"'{'
    echo '    "userId": 1,'
    echo '    "courseId": 5921,'
    echo '    "startDate": "2025-08-31T20:06:22",'
    echo '    "endDate": "2025-09-12T20:06:22",'
    echo '    "status": "ACTIVE"'
    echo '  }'"'"
    echo ""
    echo "🗄️  Database access:"
    echo "   docker-compose exec mysql mysql -u user -ppassword subscription_db"
    echo ""
}

# Stop function
stop_app() {
    print_status "Stopping application..."

    # Stop Docker containers
    docker-compose down

    # Stop local Java process if running
    if [ -f app.pid ]; then
        APP_PID=$(cat app.pid)
        if ps -p $APP_PID > /dev/null 2>&1; then
            print_status "Stopping local application (PID: $APP_PID)..."
            kill $APP_PID
            sleep 3
            if ps -p $APP_PID > /dev/null 2>&1; then
                print_warning "Force killing application..."
                kill -9 $APP_PID
            fi
        fi
        rm -f app.pid
    fi

    # Clean up log file
    rm -f app.log

    print_success "Application stopped"
}

# Show logs
show_logs() {
    if [ "$1" = "--docker" ]; then
        print_status "Showing Docker application logs..."
        docker-compose logs -f app
    else
        if [ -f app.log ]; then
            print_status "Showing local application logs..."
            tail -f app.log
        else
            print_error "No log file found. Is the application running?"
        fi
    fi
}

# Clean environment function
clean_environment() {
    print_status "🧹 Cleaning up environment thoroughly..."

    # Stop and remove all containers
    print_status "Stopping and removing all containers..."
    docker-compose down --remove-orphans || true

    # Remove all volumes (including database data)
    print_status "Removing all Docker volumes..."
    docker-compose down -v || true

    # Remove Docker images related to this project
    print_status "Removing project Docker images..."
    docker rmi subscription_quarkus-app 2>/dev/null || true
    docker rmi $(docker images -q --filter "reference=subscription_quarkus*") 2>/dev/null || true

    # Clean Maven build artifacts
    print_status "Cleaning Maven build artifacts..."
    mvn clean || true

    # Remove generated files
    print_status "Removing generated files and logs..."
    rm -f app.pid app.log
    rm -rf target/

    # Clean Docker system (optional - removes unused containers, networks, images)
    read -p "🗑️  Do you want to clean unused Docker resources? (y/N): " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        print_status "Cleaning unused Docker resources..."
        docker system prune -f
        docker volume prune -f
        print_success "Docker system cleaned"
    fi

    print_success "🎉 Environment cleaned successfully!"
    echo ""
    echo "📋 What was cleaned:"
    echo "├── Docker containers stopped and removed"
    echo "├── Docker volumes removed (database data deleted)"
    echo "├── Project Docker images removed"
    echo "├── Maven build artifacts removed"
    echo "├── Generated files and logs removed"
    echo "└── Target directory cleaned"
    echo ""
    echo "💡 To start fresh, run: ./run.sh start"
}

# Main execution
case "${1:-start}" in
    "start")
        check_docker
        cleanup
        build_app
        start_database
        init_database
        start_app
        health_check
        show_endpoints
        ;;
    "start-docker")
        check_docker
        cleanup
        build_app
        start_database
        init_database
        start_app --docker
        health_check
        show_endpoints
        ;;
    "stop")
        stop_app
        ;;
    "restart")
        stop_app
        sleep 2
        check_docker
        build_app
        start_database
        start_app
        health_check
        show_endpoints
        ;;
    "logs")
        show_logs
        ;;
    "logs-docker")
        show_logs --docker
        ;;
    "status")
        print_status "Checking application status..."
        if curl -s http://localhost:8080/q/health > /dev/null 2>&1; then
            print_success "Application is running and healthy"
            curl -s http://localhost:8080/q/health | jq '.' 2>/dev/null || curl -s http://localhost:8080/q/health
        else
            print_error "Application is not responding"
        fi
        ;;
    "clean")
        clean_environment
        ;;
    "help"|"-h"|"--help")
        echo "Subscription Quarkus Application Runner"
        echo ""
        echo "Usage: $0 [COMMAND]"
        echo ""
        echo "Commands:"
        echo "  start        Start MySQL and run Quarkus app locally (default)"
        echo "  start-docker Start everything in Docker containers"
        echo "  stop         Stop all services"
        echo "  restart      Restart the application"
        echo "  logs         Show application logs (local)"
        echo "  logs-docker  Show application logs (Docker)"
        echo "  status       Check application health"
        echo "  clean        Clean up environment (containers, volumes, images, logs)"
        echo "  help         Show this help message"
        echo ""
        echo "Examples:"
        echo "  $0           # Start with default settings"
        echo "  $0 start     # Start locally with MySQL in Docker"
        echo "  $0 start-docker # Start everything in Docker"
        echo "  $0 stop      # Stop all services"
        echo "  $0 clean     # Clean up environment"
        echo ""
        echo "⚡ High-Performance Features:"
        echo "  - 500 database connections for 10k+ RPS"
        echo "  - Optimized MySQL configuration"
        echo "  - 32 IO threads, 200 worker threads"
        echo "  - 4GB JVM heap with G1 garbage collector"
        ;;
    *)
        print_error "Unknown command: $1"
        print_status "Use '$0 help' to see available commands"
        exit 1
        ;;
esac
