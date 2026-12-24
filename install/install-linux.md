# Linux installation

## 1. JDK 21

Use Eclipse Temurin 21 LTS or your organization's approved JDK 21 package. Package names vary by distribution.

Ubuntu/Debian:

```bash
sudo apt-get update
sudo apt-get install -y wget apt-transport-https
# Add the Eclipse Adoptium repository using the process approved by your organization,
# or install the organization-approved JDK 21 package.
java -version
```

Fedora/RHEL:

```bash
sudo dnf install -y java-21-openjdk-devel
```

Set `JAVA_HOME` explicitly:

```bash
readlink -f "$(command -v java)"
export JAVA_HOME="/usr/lib/jvm/java-21-openjdk"
echo 'export JAVA_HOME="/usr/lib/jvm/java-21-openjdk"' >> ~/.bashrc
export PATH="$JAVA_HOME/bin:$PATH"
java -version
javac -version
```

Adjust `JAVA_HOME` to the actual JDK path returned by `readlink`.

Expected output: JDK 21 and a vendor line for Temurin or the approved distribution.

## 2. Maven

Ubuntu/Debian:

```bash
sudo apt-get install -y maven
```

Fedora/RHEL:

```bash
sudo dnf install -y maven
```

Required floor: Maven 3.9.9. Configure corporate proxy/mirror values in `~/.m2/settings.xml` as described in [the overview](install.md#corporate-proxy-and-mirror-settings).

## 3. IDE

Install IntelliJ IDEA or VS Code and the Microsoft Extension Pack for Java. Open `quickstart-project/pom.xml` or the setup folder, select JDK 21, and confirm Maven indexing and project import complete successfully.

## 4. Git

Ubuntu/Debian:

```bash
sudo apt-get install -y git
```

Fedora/RHEL:

```bash
sudo dnf install -y git
```

```bash
git --version
git config --global core.autocrlf input
git config --global init.defaultBranch main
```

Clone the course lab project when the course-delivery process provides its URL:

```bash
git clone "<LAB_REPOSITORY_URL>" ~/agentcore-course-labs
cd ~/agentcore-course-labs
git status
```

Do not add machine-specific paths or credentials to Git.

## 5. AWS CLI v2

Use the AWS CLI v2 installer for your distribution. Download and verify only from the AWS CLI installation documentation approved by your organization. Then verify:

```bash
aws --version
aws configure
export AWS_REGION="<REGION>"
aws sts get-caller-identity
```

Expected output: the AWS CLI v2 version and a JSON identity object containing the sandbox account and ARN. Do not paste access keys or session tokens.

## 6. Docker

Docker Desktop is not required by default. Lab 2.1 uses an ARM64 Dockerfile and a remote-build path. Install Docker or Podman only if a later lab explicitly requires it.

```bash
docker --version
docker buildx version
```

If neither command exists and no local container workflow is required, leave it uninstalled.

## 7. Smoke build

```bash
cd quickstart-project
mvn clean test
```

The first run downloads dependencies and may take several minutes. Run before class.

## 8. Verification script

```bash
./verify/verify.sh
```
