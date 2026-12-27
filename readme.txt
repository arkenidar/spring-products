# spring-products

A minimal Spring Boot REST API for products, backed by JDBC (MySQL / MariaDB).

## Requirements
- Java 17+ (tested on 21 and 25)
- Maven 3.6.3+
- MySQL or MariaDB

## Database setup
Create the database, then run the schema:

    mysql -u root -p < product.sql

## Configuration
The app reads its configuration from environment variables:

| Variable      | Default | Description                  |
|---------------|---------|------------------------------|
| DB_USERNAME   | -       | Database user (required)     |
| DB_PASSWORD   | -       | Database password (required) |
| SERVER_PORT   | 8080    | HTTP port                    |
| CONTEXT_PATH  | /       | Servlet context path         |

You can put them in a gitignored `.env` file (see `.env.example`).

## Build & run
    mvn package
    java -jar target/spring-products-0.0.1-SNAPSHOT.jar

or during development:

    mvn spring-boot:run

## Deployment
See [docs/deployment.md](docs/deployment.md) for the test-first deploy workflow
(build → rsync/scp to live → smoke test → commit from the server).

## Endpoints
- `GET  /api/products`      - list all products
- `GET  /api/products/{id}` - get a single product (404 if not found)
- `POST /api/products`      - create a product (JSON body)
- `GET  /list`              - legacy alias for the list (kept for compatibility)
- `GET  /`                  - redirects to `/list`

### Examples
    curl http://localhost:8080/api/products

    curl -X POST http://localhost:8080/api/products \
      -H 'Content-Type: application/json' \
      -d '{"name":"name1","description":"this is cool","availability":10,"price":100}'

    curl http://localhost:8080/api/products/1

    curl http://localhost:8080/list
