# Student Registration System – CI/CD with AWS

A Flask-based Student Registration System that allows users to manage student records using MongoDB. This project also implements an automated CI/CD pipeline using **GitHub Actions, Docker, Amazon ECR, Amazon EC2, and AWS Systems Manager (SSM)**.

The pipeline automatically tests, builds, publishes, deploys, and verifies the application whenever code is pushed to the `main` branch.

## Application Features

- List all students on the home page.
- Add new student records.
- Update existing student details.
- Delete student records with confirmation.
- Responsive UI using Bootstrap 5.
- MongoDB Atlas integration.

## Technology Stack

| Component | Technology |
|---|---|
| Backend | Python, Flask |
| Database | MongoDB Atlas |
| Frontend | HTML, Jinja2, Bootstrap 5 |
| Testing | Pytest |
| Containerization | Docker |
| Source Control | Git, GitHub |
| CI/CD | GitHub Actions |
| Container Registry | Amazon ECR |
| Deployment | Amazon EC2 |
| Remote Execution | AWS Systems Manager (SSM) |
| Secrets Management | AWS Systems Manager Parameter Store |
| Notifications | Gmail SMTP |

## CI/CD Architecture

### Pipeline Flow

1. Developer pushes code to the GitHub `main` branch.
2. GitHub Actions automatically triggers the workflow.
3. Python dependencies are installed.
4. Pytest executes the application test cases.
5. Docker builds the application image using the Git commit SHA as its tag.
6. The image is pushed to Amazon ECR.
7. GitHub Actions authenticates to AWS using OpenID Connect (OIDC).
8. The deployment job uses AWS Systems Manager to execute deployment commands on EC2.
9. EC2 retrieves application secrets from AWS Systems Manager Parameter Store.
10. EC2 authenticates with ECR, pulls the latest image, and starts the application container.
11. The deployment job verifies the application's `/health` endpoint.
12. A notification job sends a success or failure email through Gmail SMTP.

### GitHub Actions Jobs

**1. build-and-push**

- Checks out the source code.
- Sets up Python 3.12.
- Installs project dependencies and pytest.
- Runs `pytest -v test_app.py`.
- Builds the Docker image.
- Tags the image using the Git commit SHA.
- Pushes the image to Amazon ECR.

**2. deploy-to-ec2**

- Runs only after successful image build and push.
- Authenticates to AWS using GitHub OIDC.
- Invokes AWS Systems Manager Run Command.
- Retrieves MongoDB URI and application secret from Parameter Store.
- Pulls the new Docker image from ECR.
- Starts the `flask-student-app` container with the restart policy `unless-stopped`.
- Maps EC2 port `8081` to application port `5000`.
- Performs an HTTP health check and fails deployment if the application does not become healthy.

**3. send-email-notification**

- Runs after the build and deployment jobs, including when either fails.
- Sends a success notification when both upstream jobs succeed.
- Sends a failure notification when the build or deployment fails.
- Uses Gmail SMTP with GitHub repository secrets.

## AWS Configuration

The project uses the following AWS services:

| AWS Service | Purpose |
|---|---|
| IAM OIDC Provider | Secure authentication from GitHub Actions |
| IAM Role | Grants GitHub Actions permission to access AWS |
| Amazon ECR | Stores Docker images |
| Amazon EC2 | Hosts the Flask application |
| AWS Systems Manager | Executes deployment commands remotely |
| Parameter Store | Stores application secrets securely |

### Amazon ECR Repository

`948218213047.dkr.ecr.ap-south-1.amazonaws.com/flask-cicd-demo`

Docker images are tagged with their corresponding Git commit SHA to maintain traceability between source code and deployed versions.

### Application Secrets

The application uses AWS Systems Manager Parameter Store SecureString parameters:

- `/flask-cicd/student/MONGO_URI`
- `/flask-cicd/student/SECRET_KEY`

GitHub repository secrets used for email notifications:

- `MAIL_USERNAME`
- `MAIL_PASSWORD`
- `MAIL_TO`

**Important:** Actual credentials, passwords, MongoDB connection strings, and secret values are not stored in the Git repository.

## Health Check

The application exposes a health endpoint:

`/health`

A successful response returns HTTP 200:

```json
{
  "status": "healthy",
  "database": "connected"
}
```

The deployment workflow uses this endpoint as a deployment verification gate.

## Local Setup Instructions

### 1. Clone the repository

```bash
git clone https://github.com/panchamsinha2000-engg/flask_Practice.git
cd flask_Practice
```

### 2. Create and activate a virtual environment

```bash
python -m venv .venv
```

Linux / macOS:

```bash
source .venv/bin/activate
```

Windows:

```bash
.venv\Scripts\activate
```

### 3. Install dependencies

```bash
pip install -r requirements.txt
```

### 4. Configure environment variables

Create a `.env` file in the project root:

```env
MONGO_URI=<your-mongodb-connection-string>
SECRET_KEY=<your-secret-key>
```

Do not commit the `.env` file to GitHub.

### 5. Run the application

```bash
python app.py
```

Open the application at:

`http://localhost:5000`

### 6. Run tests

```bash
pytest -v test_app.py
```

## Docker Usage

Build the Docker image:

```bash
docker build -t flask-student-app:1.0 .
```

Run the container:

```bash
docker run -d \
  --name flask-student-app \
  -p 5001:5000 \
  flask-student-app:1.0
```

Verify the application:

```bash
curl http://localhost:5001/health
```

## Project Structure

```text
flask_Practice/
│
├── .github/
│   └── workflows/
│       └── ci-cd.yml
│
├── templates/
│   ├── base.html
│   ├── index.html
│   ├── add_student.html
│   └── update_student.html
│
├── app.py
├── test_app.py
├── requirements.txt
├── Dockerfile
├── .dockerignore
├── .gitignore
└── README.md
```

## CI/CD Validation and Evidence

The pipeline was validated through both successful and intentional failure scenarios.

**Successful pipeline execution**

- Automated tests passed.
- Docker image was built and pushed to ECR.
- EC2 deployment completed.
- Application health check returned HTTP 200.
- Success notification was received by email.

**Intentional failure scenario**

- An expected HTTP status in a test case was deliberately changed to produce a test failure.
- GitHub Actions correctly marked the build job as failed.
- Deployment was skipped.
- Failure notification was successfully delivered by email.
- The original test was restored and the pipeline was executed successfully again.

## Repository

GitHub: https://github.com/panchamsinha2000-engg/flask_Practice

## License

MIT License
