# Windows installation

Run PowerShell without administrator elevation except where a package installer requires it.

## 1. JDK 21

Install Eclipse Temurin 21 LTS with Windows Package Manager:

```powershell
winget install EclipseAdoptium.Temurin.21.JDK
```

Open a new PowerShell window. Set `JAVA_HOME` as a machine or user environment variable, for example:

```powershell
$jdk = (Get-Command java).Source
$javaHome = (& $jdk -XshowSettings:properties -version 2>&1 |
  Select-String "java.home").Line.Split("=", 2)[1].Trim()
[Environment]::SetEnvironmentVariable(
  "JAVA_HOME",
  $javaHome,
  "User"
)
```

Adjust the path if the JDK is in a different directory. Verify:

```powershell
$env:JAVA_HOME = [Environment]::GetEnvironmentVariable("JAVA_HOME","User")
$env:Path = "$env:JAVA_HOME\bin;$env:Path"
java -version
javac -version
Get-ChildItem Env:JAVA_HOME
```

Expected output: a `21` major version and a Temurin/OpenJDK vendor line.

## 2. Maven

```powershell
winget install Apache.Maven
mvn -version
```

Required floor: Maven 3.9.9. Configure proxy/mirror values in `%USERPROFILE%\.m2\settings.xml` as described in [the overview](install.md#corporate-proxy-and-mirror-settings).

## 3. IDE

Install IntelliJ IDEA or VS Code. In VS Code install the Microsoft Extension Pack for Java.

Open the setup folder and import `quickstart-project` as a Maven project. In IntelliJ IDEA use **Open** on `quickstart-project/pom.xml` or **Import from External Model -> Maven**. Select JDK 21 and confirm Maven resolves dependencies without errors.

## 4. Git

```powershell
winget install Git.Git
git --version
git config --global core.autocrlf true
git config --global init.defaultBranch main
git config --global --get core.autocrlf
```

Lab materials are provided in class. Do not clone a lab repository or expect a repository URL before the delivery model is confirmed.

Optional, organization-approved Git long paths:

```powershell
git config --global core.longpaths true
```

Optional Windows registry setting (requires administrator elevation):

```powershell
New-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Control\FileSystem" `
  -Name LongPathsEnabled -Value 1 -PropertyType DWord -Force
```

## 5. AWS CLI v2

```powershell
winget install Amazon.AWSCLI
aws --version
$env:AWS_REGION="<REGION>"
```

If the course supplies SSO, configure it first:

```powershell
aws configure sso
$env:AWS_REGION="<REGION>"
```

The course sandbox credential source and account model are open preflight items. Use the named profile or SSO process supplied for the course rather than personal or production credentials.

Verify:

```powershell
aws sts get-caller-identity
```

Expected output: a JSON object containing the sandbox account and ARN. Do not paste access keys or session tokens.

## 6. Docker

Do not install Docker Desktop by default. Lab 2.1 uses an ARM64 Dockerfile and a remote-build path. If a future lab instruction explicitly requires Docker, install Docker Desktop only for that workflow and configure an appropriate WSL 2 backend:

```powershell
wsl --status
docker --version
docker buildx version
```

## 7. Smoke build

```powershell
cd quickstart-project
mvn clean test
```

The first run downloads dependencies and may take several minutes. Corporate antivirus or proxy restrictions may block downloads; run this before class.

## 8. Verification script

From the setup repository:

```powershell
powershell -ExecutionPolicy Bypass -File .\verify\verify.ps1
```
