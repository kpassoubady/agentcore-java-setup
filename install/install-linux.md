# Linux installation

## 1. JDK 21

Use Eclipse Temurin 21 LTS or your organization's approved JDK 21 package. Package names vary by distribution.

Ubuntu/Debian:

```bash
sudo apt-get update
sudo apt-get install -y curl unzip wget gpg
sudo mkdir -p /etc/apt/keyrings
wget -qO - https://packages.adoptium.net/artifactory/api/gpg/key/public |
  sudo gpg --dearmor -o /etc/apt/keyrings/adoptium.gpg
echo "deb [signed-by=/etc/apt/keyrings/adoptium.gpg] https://packages.adoptium.net/artifactory/deb $(. /etc/os-release && echo "$VERSION_CODENAME") main" |
  sudo tee /etc/apt/sources.list.d/adoptium.list
sudo apt-get update
sudo apt-get install -y temurin-21-jdk
java -version
javac -version
```

Fedora/RHEL:

```bash
sudo dnf install -y curl unzip java-21-openjdk-devel
```

Set `JAVA_HOME` explicitly:

```bash
export JAVA_HOME="$(dirname "$(dirname "$(readlink -f "$(command -v java)")")")"
grep -qxF 'export JAVA_HOME="$(dirname "$(dirname "$(readlink -f "$(command -v java)")")")"' ~/.bashrc ||
  echo 'export JAVA_HOME="$(dirname "$(dirname "$(readlink -f "$(command -v java)")")")"' >> ~/.bashrc
grep -qxF 'export PATH="$JAVA_HOME/bin:$PATH"' ~/.bashrc ||
  echo 'export PATH="$JAVA_HOME/bin:$PATH"' >> ~/.bashrc
export PATH="$JAVA_HOME/bin:$PATH"
javac -version
```

Adjust `JAVA_HOME` to the actual JDK path returned by `readlink`.

Expected output: JDK 21 and a vendor line for Temurin or the approved distribution.

## 2. Maven

Ubuntu/Debian:

```bash
cd /tmp
wget https://archive.apache.org/dist/maven/maven-3/3.9.9/binaries/apache-maven-3.9.9-bin.tar.gz
sudo mkdir -p /opt/maven
sudo tar -xzf apache-maven-3.9.9-bin.tar.gz -C /opt/maven --strip-components=1
grep -qxF 'export MAVEN_HOME=/opt/maven' ~/.bashrc ||
  echo 'export MAVEN_HOME=/opt/maven' >> ~/.bashrc
grep -qxF 'export PATH="$MAVEN_HOME/bin:$PATH"' ~/.bashrc ||
  echo 'export PATH="$MAVEN_HOME/bin:$PATH"' >> ~/.bashrc
export MAVEN_HOME=/opt/maven
export PATH="$MAVEN_HOME/bin:$PATH"
mvn -version
```

Fedora/RHEL:

```bash
cd /tmp
wget https://archive.apache.org/dist/maven/maven-3/3.9.9/binaries/apache-maven-3.9.9-bin.tar.gz
sudo mkdir -p /opt/maven
sudo tar -xzf apache-maven-3.9.9-bin.tar.gz -C /opt/maven --strip-components=1
grep -qxF 'export MAVEN_HOME=/opt/maven' ~/.bashrc ||
  echo 'export MAVEN_HOME=/opt/maven' >> ~/.bashrc
grep -qxF 'export PATH="$MAVEN_HOME/bin:$PATH"' ~/.bashrc ||
  echo 'export PATH="$MAVEN_HOME/bin:$PATH"' >> ~/.bashrc
export MAVEN_HOME=/opt/maven
export PATH="$MAVEN_HOME/bin:$PATH"
mvn -version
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

Lab materials are provided in class. Do not clone a lab repository or expect a repository URL before the delivery model is confirmed.

Do not add machine-specific paths or credentials to Git.

## 5. AWS CLI v2

On Ubuntu/Debian or Fedora/RHEL, install AWS CLI v2 for the detected architecture:

```bash
cd /tmp
case "$(uname -m)" in
  x86_64) curl "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" -o "awscliv2.zip" ;;
  aarch64|arm64) curl "https://awscli.amazonaws.com/awscli-exe-linux-aarch64.zip" -o "awscliv2.zip" ;;
  *) echo "Unsupported architecture: $(uname -m)"; echo "Stop: use a supported x86_64 or arm64 system."; ;;
esac
unzip -q awscliv2.zip
sudo ./aws/install --update
aws --version
```

Configure the sandbox credentials using the source supplied for the course. When SSO is supplied, start with SSO:

```bash
aws configure sso
export AWS_REGION="<REGION>"
```

When the course process provides a named profile or temporary credentials instead of SSO, use that supplied process. Access-key variables and `aws configure` are appropriate only when explicitly instructed. The AWS credentials must come from the course sandbox process, not from personal or production accounts.

Verify identity:

```bash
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
