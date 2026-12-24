# macOS installation

## 1. JDK 21

Install Eclipse Temurin 21 LTS. A maintained JDK 21 update is acceptable.

```bash
brew install --cask temurin@21
```

Set `JAVA_HOME` for the current and future shells:

```bash
export JAVA_HOME=$(/usr/libexec/java_home -v 21)
export PATH="$JAVA_HOME/bin:$PATH"
grep -qxF 'export JAVA_HOME=$(/usr/libexec/java_home -v 21)' ~/.zshrc ||
  echo 'export JAVA_HOME=$(/usr/libexec/java_home -v 21)' >> ~/.zshrc
grep -qxF 'export PATH="$JAVA_HOME/bin:$PATH"' ~/.zshrc ||
  echo 'export PATH="$JAVA_HOME/bin:$PATH"' >> ~/.zshrc
java -version
```

Expected output: a `21` major version and an Eclipse Temurin vendor line or equivalent `OpenJDK` output.

Verify:

```bash
echo "$JAVA_HOME"
java -version
javac -version
```

## 2. Maven

```bash
brew install maven
mvn -version
```

Required floor: Maven 3.9.9. Corporate proxy and mirror configuration: [overview](install.md#corporate-proxy-and-mirror-settings).

## 3. IDE

Install IntelliJ IDEA or VS Code:

- IntelliJ IDEA Community or Ultimate
- VS Code with the Microsoft Extension Pack for Java

Import the setup smoke build with **Open Folder** or **Import as Maven Project**, select JDK 21, and wait for dependency indexing. VS Code should recognize `pom.xml`; IntelliJ IDEA should show Maven modules in the Maven tool window.

## 4. Git

```bash
brew install git
git --version
git config --global core.autocrlf input
git config --global init.defaultBranch main
git config --global --get core.autocrlf
```

Lab materials are provided in class. Do not clone a lab repository or expect a repository URL before the delivery model is confirmed.

Do not add machine-specific paths or credentials to Git.

## 5. AWS CLI v2

```bash
brew install awscli
aws --version
```

Configure the sandbox credentials using the source supplied for the course:

```bash
aws configure sso
export AWS_REGION="<REGION>"
```

When the course process provides SSO, start with `aws configure sso`. When it provides temporary credentials or a named profile instead, use that supplied process. Access-key variables and `aws configure` are appropriate only when explicitly instructed by the course. The AWS credentials must come from the course sandbox process, not from personal or production accounts.

Verify identity:

```bash
aws sts get-caller-identity
```

Expected output: a JSON object containing the sandbox account and an ARN. Do not paste access keys or session tokens. Account values and the required region are open customer preflight items.

## 6. Docker

Docker Desktop is not required by default for Lab 2.1. The starter project supplies an ARM64 Dockerfile and a remote-build path, and the learner must not build ARM64 locally. Verify Docker only when the lab instructions later explicitly require a local container:

```bash
docker --version
docker buildx version
```

If neither command exists and the lab's remote path is the only workflow, leave Docker uninstalled.

## 7. Smoke build

```bash
cd quickstart-project
mvn clean test
```

The first run downloads dependencies and may take several minutes. Run this before class. A successful result ends with `BUILD SUCCESS` and an unambiguous pass marker.

## 8. Verification script

From the setup repository:

```bash
./verify/verify.sh
```
