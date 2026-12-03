# Java Web Application CI/CD with Jenkins, Maven, GitHub Webhooks, and Apache Tomcat

> **Educational project:** This repository documents a hands-on CI/CD learning project using one AWS EC2 instance. It is intended for students and beginners who want to understand how a Java web application can be built and deployed automatically after a GitHub push.

## Table of contents

- [1. Project overview](#1-project-overview)
- [2. Architecture](#2-architecture)
- [3. Tools and technologies](#3-tools-and-technologies)
- [4. Environment used in this project](#4-environment-used-in-this-project)
- [5. How the CI/CD workflow works](#5-how-the-cicd-workflow-works)
- [6. Prerequisites](#6-prerequisites)
- [7. EC2 and port configuration](#7-ec2-and-port-configuration)
- [8. Verify Java, Jenkins, Maven, and Tomcat](#8-verify-java-jenkins-maven-and-tomcat)
- [9. Configure Tomcat for Jenkins deployment](#9-configure-tomcat-for-jenkins-deployment)
- [10. Configure Jenkins credentials](#10-configure-jenkins-credentials)
- [11. Build and deploy the application](#11-build-and-deploy-the-application)
- [12. Configure the GitHub webhook](#12-configure-the-github-webhook)
- [13. Test automatic deployment](#13-test-automatic-deployment)
- [14. Troubleshooting guide](#14-troubleshooting-guide)
- [15. Important security practices](#15-important-security-practices)
- [16. What this project demonstrates](#16-what-this-project-demonstrates)
- [17. Improvements to explore](#17-improvements-to-explore)
- [18. Quick command reference](#18-quick-command-reference)
- [19. Project status and evidence notes](#19-project-status-and-evidence-notes)

---

## 1. Project overview

The goal is to automate the delivery of a Java web application:

1. A developer pushes code to GitHub.
2. GitHub sends a webhook notification to Jenkins.
3. Jenkins checks out the source code.
4. Maven compiles the application, runs the configured test phase, and packages it as a WAR file.
5. Jenkins deploys the WAR file to Apache Tomcat through the Tomcat Manager text API.
6. The updated application can be viewed through the Tomcat application URL.

The project uses **one EC2 instance** to host both Jenkins and Tomcat. They use different TCP ports, so they can run on the same machine.

This is a learning/demo setup. A production system would normally separate build and runtime workloads and use stronger network and deployment controls.

## 2. Architecture

```text
Developer
   |
   | git push
   v
GitHub repository (master branch)
   |
   | GitHub webhook
   v
Jenkins on AWS EC2 :8081
   |
   | 1. Checkout source
   | 2. mvn -B clean package
   | 3. Verify WAR artifact
   | 4. Deploy through Tomcat Manager API
   v
Apache Tomcat on the same EC2 :8080
   |
   v
Java web application
```

### Important distinction

GitHub does **not** deploy directly to Tomcat. GitHub notifies Jenkins. Jenkins performs the build and deployment.

### One-instance design

| Component | Location | Port / endpoint |
|---|---|---|
| Jenkins | Same EC2 instance | `8081` |
| Apache Tomcat | Same EC2 instance | `8080` |
| Tomcat Manager text API | Local Tomcat endpoint | `http://127.0.0.1:8080/manager/text/` |
| Java application | Tomcat | Example context path: `/sample` |

The original learning material may describe a two-instance design. The implementation documented here uses one EC2 instance, as described in the troubleshooting conversation. Do not mix the network instructions for a two-instance architecture with this one-instance setup.

## 3. Tools and technologies

- **AWS EC2** — virtual machine hosting the demo environment.
- **Linux** — operating system used to manage the services.
- **Java 21** — Java runtime/development environment reported as installed.
- **Jenkins** — automation server.
- **Git and GitHub** — source control and webhook event source.
- **Apache Maven** — builds the Java web application and packages the WAR.
- **Apache Tomcat 9** — servlet container that runs the WAR application.
- **Tomcat Manager text API** — endpoint used by automation to deploy the WAR.

## 4. Environment used in this project

The following values were visible in the supplied project troubleshooting logs. They describe the environment at the time of the captured session; your current instance may differ.

| Setting | Value recorded |
|---|---|
| EC2 layout | One EC2 instance for Jenkins and Tomcat |
| Java | Java 21 was reported as installed |
| Jenkins URL/port | Port `8081` |
| Tomcat HTTP port | Port `8080` |
| Tomcat version/path | Tomcat `9.0.124`, running from `/tmp/apache-tomcat-9.0.124` |
| Tomcat configuration | `/tmp/apache-tomcat-9.0.124/conf/tomcat-users.xml` |
| Jenkins job/workspace | `Java-CICD-Pipeline` / `/var/lib/jenkins/workspace/Java-CICD-Pipeline` |
| GitHub repository | `https://github.com/Ravendranmanogar/Java` |
| Branch in captured build | `master` |
| Maven artifact | `target/maven-web-application.war` |
| Artifact size in captured build | Approximately `5.1 MB` |
| Jenkins credential ID expected by pipeline | `tomcat-deploy` |
| Tomcat deployment username used in the instructions | `deployer` |

**Do not copy the public IP address from old console output into your own setup.** EC2 public IPs can change. Use your current instance address when accessing Jenkins or the application.

## 5. How the CI/CD workflow works

### Stage 1 — Source control

The Java application and its `Jenkinsfile` are stored in GitHub. The captured Jenkins build checked out the `master` branch.

### Stage 2 — Webhook notification

When a configured GitHub event occurs (normally a push), GitHub sends an HTTP request to Jenkins. Jenkins must have the GitHub hook trigger enabled on the pipeline job.

### Stage 3 — Checkout

Jenkins retrieves the latest source code from the configured repository.

### Stage 4 — Build

The captured build ran:

```bash
mvn -B clean package
```

Maven performs the configured build lifecycle and creates a WAR package.

### Stage 5 — Verify the WAR

The captured pipeline checked that the artifact existed and listed its size:

```bash
test -f target/maven-web-application.war
ls -lh target/maven-web-application.war
```

### Stage 6 — Deploy to Tomcat

Jenkins uses a stored credential to authenticate with Tomcat Manager and deploy the WAR. The Tomcat Manager text API is used for automation.

### Stage 7 — Verify deployment

The pipeline should verify that the deployed application responds successfully. A successful build alone does not prove that the application was deployed or that the latest version is visible.

## 6. Prerequisites

Before starting, prepare:

- An AWS account and an EC2 instance.
- SSH access to the instance.
- Java installed.
- Jenkins installed and accessible.
- Apache Tomcat installed and running.
- Maven available to the Jenkins build environment.
- A GitHub repository containing the Java Maven web application.
- A Jenkins Pipeline job that reads the `Jenkinsfile` from source control.
- A GitHub webhook configured to notify Jenkins.

Check the installed Java and Maven versions:

```bash
java -version
mvn -version
```

If Maven is not found when Jenkins runs the job, install/configure Maven for the Jenkins environment and confirm that the Jenkins service can find it in its `PATH`.

## 7. EC2 and port configuration

The captured setup used these ports:

| Port | Purpose |
|---|---|
| `22` | SSH administration |
| `8081` | Jenkins web interface and webhook endpoint |
| `8080` | Tomcat HTTP and application access |

Create inbound rules in the EC2 security group appropriate to your environment:

- SSH (`22`): restrict to your trusted administration IP.
- Jenkins (`8081`): restrict to trusted users or an approved webhook ingress design.
- Tomcat (`8080`): allow only the clients that need to access the application.

Because Jenkins and Tomcat are on the same EC2 instance, Jenkins can communicate with Tomcat using `127.0.0.1` or `localhost`. The deployment itself does not require exposing the Tomcat Manager API to the public internet.

**Security note:** Do not leave Jenkins or Tomcat Manager open to `0.0.0.0/0` as a permanent configuration. If a temporary connectivity test requires a broad rule, remove it immediately afterward and replace it with a restricted design.

## 8. Verify Java, Jenkins, Maven, and Tomcat

### 8.1 Check Java

```bash
java -version
```

The project notes say Java 21 was installed. Confirm the version on your own server rather than assuming it is unchanged.

### 8.2 Check Jenkins

Open Jenkins using your current EC2 public address or DNS name:

```text
http://<EC2-PUBLIC-IP-OR-DNS>:8081
```

If Jenkins does not load, check the Jenkins service and listening port:

```bash
sudo systemctl status jenkins
sudo ss -lntp | grep 8081
```

### 8.3 Identify the active Tomcat process

The captured process output showed Tomcat running from `/tmp/apache-tomcat-9.0.124`.

Check the process:

```bash
ps -ef | grep '[o]rg.apache.catalina.startup.Bootstrap'
```

Check the listening port:

```bash
sudo ss -lntp | grep 8080
```

Check Tomcat locally:

```bash
curl -I http://127.0.0.1:8080/
```

A local HTTP response confirms that something is answering on that endpoint. It does not yet prove Manager authentication or application deployment.

### 8.4 Check Tomcat logs

For the path captured in this project:

```bash
cd /tmp/apache-tomcat-9.0.124
tail -n 80 logs/catalina.out
```

Look for startup failures, port conflicts, permission errors, or Java exceptions.

### 8.5 Check the configured connector port

```bash
grep -n 'Connector' /tmp/apache-tomcat-9.0.124/conf/server.xml
```

Confirm that the HTTP connector uses port `8080`. If your Tomcat installation is in a different directory, use that installation's `conf/server.xml`.

> **Important:** The `/tmp` directory is generally temporary storage. For a durable server setup, move Tomcat to a stable location such as `/opt` or `/usr/local`, configure a dedicated service account, and manage it with `systemd`. The path above is retained here because it is the path shown in the captured working session.

## 9. Configure Tomcat for Jenkins deployment

Jenkins needs a Tomcat account with the `manager-script` role to use the Tomcat Manager text API.

### 9.1 Find the active Tomcat configuration

Do not edit a random `tomcat-users.xml` file if more than one Tomcat installation exists.

The captured commands were:

```bash
sudo find / -name tomcat-users.xml 2>/dev/null
ps -ef | grep '[o]rg.apache.catalina.startup.Bootstrap'
```

The recorded active configuration path was:

```text
/tmp/apache-tomcat-9.0.124/conf/tomcat-users.xml
```

Confirm the active process and actual path on your server before editing.

### 9.2 Add the deployment role and user

Open the file:

```bash
sudo nano /tmp/apache-tomcat-9.0.124/conf/tomcat-users.xml
```

Inside the existing `<tomcat-users>` root element, add the following entries before the closing `</tomcat-users>` tag:

```xml
<role rolename="manager-script"/>
<user username="deployer"
      password="REPLACE_WITH_A_STRONG_UNIQUE_PASSWORD"
      roles="manager-script"/>
```

Notes:

- Keep one valid `<tomcat-users>` root element.
- Do not put these entries outside the root element.
- Do not use the example password.
- Do not commit the real password to GitHub.
- The `manager-script` role is intended for the text API used by deployment tools.
- Do not grant `manager-gui` unless you separately need browser-based Manager access. Keep roles limited to the required function.

Save the file.

### 9.3 Restart Tomcat

For the manually extracted installation shown in the captured session:

```bash
/tmp/apache-tomcat-9.0.124/bin/shutdown.sh
/tmp/apache-tomcat-9.0.124/bin/startup.sh
```

If Tomcat is managed by `systemd`, use the actual service name instead:

```bash
sudo systemctl restart <tomcat-service-name>
sudo systemctl status <tomcat-service-name>
```

Do not run both restart methods blindly. Use the method that matches how your Tomcat instance is managed.

### 9.4 Test the Tomcat Manager API locally

Run:

```bash
curl -i -u deployer http://127.0.0.1:8080/manager/text/list
```

Enter the password when prompted.

Expected successful response begins with HTTP `200` and includes a message similar to:

```text
OK - Listed applications for virtual host
```

The response may list deployed applications such as `/`, `/manager`, and `/host-manager`.

Do not continue to Jenkins deployment until this local authentication test succeeds.

## 10. Configure Jenkins credentials

The captured pipeline failed because it expected a credential ID that did not exist:

```text
ERROR: Could not find credentials entry with ID 'tomcat-deploy'
```

Create the credential in Jenkins:

1. Open **Manage Jenkins**.
2. Go to **Credentials**.
3. Open the appropriate store/domain, normally **System → Global credentials**.
4. Select **Add Credentials**.
5. Choose **Username with password**.
6. Enter the Tomcat deployment username and the same password configured in `tomcat-users.xml`.
7. Set the ID to exactly:

```text
tomcat-deploy
```

8. Save.

| Jenkins field | Value |
|---|---|
| Kind | Username with password |
| Username | `deployer` |
| Password | Same secret as the Tomcat user |
| ID | `tomcat-deploy` |
| Scope | Global, if required by the job configuration |

The credential ID is case-sensitive in the sense that the pipeline must refer to the same ID. Do not store the password directly in the Jenkinsfile.

## 11. Build and deploy the application

### 11.1 Confirm the Jenkins job

The captured job name was:

```text
Java-CICD-Pipeline
```

The workspace shown in the build log was:

```text
/var/lib/jenkins/workspace/Java-CICD-Pipeline
```

The repository used in the captured build was:

```text
https://github.com/Ravendranmanogar/Java
```

The captured build checked out the `master` branch.

### 11.2 Run the build

The build command shown in the Jenkins console was:

```bash
mvn -B clean package
```

### 11.3 Verify the artifact

The captured build created:

```text
target/maven-web-application.war
```

The console output showed a file size of approximately `5.1 MB` and reported:

```text
BUILD SUCCESS
```

The pipeline also ran:

```bash
test -f target/maven-web-application.war
ls -lh target/maven-web-application.war
```

### 11.4 Deploy through Tomcat Manager

The deployment endpoint uses the Tomcat Manager text API. For a WAR named `maven-web-application.war` and a context path `/sample`, the equivalent manual deployment command is:

```bash
curl --fail --show-error \
  -u deployer \
  -T target/maven-web-application.war \
  "http://127.0.0.1:8080/manager/text/deploy?path=/sample&update=true"
```

Enter the password when prompted.

This is a manual diagnostic/example command. In the Jenkins pipeline, use Jenkins Credentials binding so the password is injected securely. Do not hard-code it in the command stored in Git.

A successful Tomcat Manager deployment normally returns an `OK` response. If the command fails, read the HTTP status and Tomcat logs before retrying.

### 11.5 Open the deployed application

If the deployment context path is `/sample`, open:

```text
http://<EC2-PUBLIC-IP-OR-DNS>:8080/sample
```

Use the actual context path configured in your deployment stage. The `/sample` path was the example value in the earlier setup instructions; confirm it matches your Jenkinsfile.

## 12. Configure the GitHub webhook

GitHub should notify Jenkins after a push. Jenkins then starts the pipeline.

### 12.1 Configure the Jenkins job trigger

1. Open the `Java-CICD-Pipeline` job.
2. Select **Configure**.
3. Find **Build Triggers**.
4. Enable **GitHub hook trigger for GITScm polling**.
5. Save the job.

The job must also be connected to the correct GitHub repository and branch.

### 12.2 Configure the webhook in GitHub

In the GitHub repository:

1. Open **Settings → Webhooks**.
2. Add or open the webhook that points to your Jenkins GitHub webhook endpoint.
3. Select the push event (or the event required by your job).
4. Save the webhook.
5. Open **Recent Deliveries** and inspect the latest delivery.

For a typical Jenkins GitHub integration, the endpoint is commonly:

```text
http://<JENKINS-HOST>:8081/github-webhook/
```

Use the actual externally reachable Jenkins URL and the correct endpoint for your Jenkins configuration. Prefer HTTPS and a secure ingress/reverse-proxy arrangement rather than exposing an unauthenticated plain-HTTP Jenkins endpoint.

### 12.3 Understand webhook status

- **HTTP 200:** GitHub successfully delivered the webhook request to the endpoint. This alone does not prove a build started or deployment succeeded.
- **HTTP 404:** Check the webhook URL/path.
- **Connection error or timeout:** Check DNS, routing, firewall/security-group rules, and whether Jenkins is reachable.
- **Webhook 200 but no Jenkins build:** Check the job trigger, repository URL, branch, event type, and Jenkins logs.

In the supplied conversation, the user reported that the webhook delivery showed success. The next check is whether the Jenkins job actually starts automatically after a new push.

## 13. Test automatic deployment

Use this end-to-end test after the manual build and deployment are working.

1. Open the Java project in GitHub.
2. Make a small visible change to a page, such as changing a heading.
3. Commit and push the change to the branch monitored by Jenkins (the captured setup used `master`).
4. Do **not** click **Build Now**.
5. Open Jenkins and confirm that a new build starts automatically.
6. Wait for all required stages to finish successfully.
7. Open the Tomcat application URL and refresh it.
8. Confirm that the new heading or content is visible.

### What counts as a successful end-to-end test?

All of these should be true:

- GitHub records a successful webhook delivery.
- Jenkins starts a new build without a manual click.
- Checkout uses the new commit.
- Maven build succeeds.
- The expected WAR is generated.
- Tomcat deployment succeeds.
- The deployed page displays the latest change.

A successful webhook delivery by itself is not the same as successful CI/CD.

## 14. Troubleshooting guide

### Problem 1 — Tomcat page shows `ERR_CONNECTION_REFUSED`

**Meaning:** The connection was refused. A common cause is that Tomcat is not listening on the requested port.

Check:

```bash
ps -ef | grep '[o]rg.apache.catalina.startup.Bootstrap'
sudo ss -lntp | grep 8080
```

Then inspect the active Tomcat logs:

```bash
tail -n 80 /tmp/apache-tomcat-9.0.124/logs/catalina.out
```

Also confirm the connector port in:

```text
/tmp/apache-tomcat-9.0.124/conf/server.xml
```

Do not assume a security-group problem until you have confirmed that Tomcat is running and listening locally.

### Problem 2 — More than one Tomcat directory exists

The troubleshooting session found Tomcat files in both:

```text
/root/apache-tomcat-9.0.124
/tmp/apache-tomcat-9.0.124
```

The active process showed:

```text
-Dcatalina.base=/tmp/apache-tomcat-9.0.124
-Dcatalina.home=/tmp/apache-tomcat-9.0.124
```

This means the process in that captured session was using the `/tmp` installation. Editing the other copy would not change the running server.

Always compare the active process with the configuration file you edit.

### Problem 3 — Jenkins says credential ID `tomcat-deploy` cannot be found

Captured error:

```text
ERROR: Could not find credentials entry with ID 'tomcat-deploy'
```

**Cause:** The pipeline referenced a credential ID that Jenkins could not find.

**Fix:** Create a Jenkins **Username with password** credential with ID exactly `tomcat-deploy`, username `deployer`, and the password configured in Tomcat.

### Problem 4 — Jenkins deployment returns HTTP 401

Captured error:

```text
curl: (22) The requested URL returned error: 401
```

The direct local API test also returned:

```text
HTTP/1.1 401
```

**Meaning:** Tomcat was reachable, but it did not accept the supplied authentication.

Check in this order:

1. Confirm which Tomcat process is running.
2. Edit that installation's `conf/tomcat-users.xml`.
3. Confirm the `deployer` user exists inside `<tomcat-users>`.
4. Confirm the user has the `manager-script` role.
5. Confirm the username and password match the Jenkins credential.
6. Restart the active Tomcat installation.
7. Retest locally with `curl -i -u deployer http://127.0.0.1:8080/manager/text/list`.
8. Only after the local test succeeds, rerun Jenkins.

Do not paste the password into chat, a terminal screenshot, a Jenkinsfile, or GitHub.

### Problem 5 — Jenkins build succeeds but deployment fails

A successful Maven build proves that the build stage produced an artifact. It does not prove Tomcat accepted the deployment.

Check:

- Does `target/maven-web-application.war` exist?
- Does the Tomcat Manager local authentication test return HTTP 200?
- Is the Manager text endpoint enabled?
- Does the pipeline use the correct credential ID?
- Does the deployment URL use the correct Tomcat port?
- Is the context path correct?
- What error appears in `logs/catalina.out`?

### Problem 6 — GitHub webhook says 200 but no automatic build starts

A 200 response confirms delivery to the webhook endpoint, not necessarily job execution.

Check:

- **GitHub hook trigger for GITScm polling** is enabled on the correct Jenkins job.
- The webhook points to the correct Jenkins host and endpoint.
- The event is a push event.
- The job tracks the branch receiving the commit.
- The Jenkins job is configured with the correct repository.
- Jenkins logs show that the webhook event was processed.

### Problem 7 — Jenkins starts automatically but the page does not change

Check each stage separately:

1. Did Jenkins check out the newest commit?
2. Did Maven create a new WAR?
3. Did the deployment stage return success?
4. Did the deployment use the expected context path?
5. Is the browser opening the correct Tomcat host and application path?
6. Is the page cached, or is the application serving a different context?

Compare the commit ID in Jenkins with the latest commit in GitHub.

### Problem 8 — Maven reports a duplicate dependency warning

The captured Maven output included:

```text
'dependencies.dependency.(groupId:artifactId:type:classifier)'
must be unique: javax.servlet:javax.servlet-api:jar
-> duplicate declaration of version 3.1.0
```

This is a warning that the dependency appears more than once in `pom.xml`. Review the dependencies section and remove the duplicate declaration if it is not intentional. The captured build still reported `BUILD SUCCESS`, but cleaning up the warning improves project quality.

### Problem 9 — Maven says no tests to run

The captured output said:

```text
No sources to compile
No tests to run
```

This means Maven did not find test sources in the expected test directory for that build. It is not proof that the application has been thoroughly tested. Add unit/integration tests and make sure the Maven test phase discovers them.

## 15. Important security practices

This is an educational setup. Apply these safeguards before using it beyond a lab:

- Never commit Tomcat passwords, Jenkins secrets, private keys, or tokens.
- Store deployment credentials in Jenkins Credentials.
- Use a strong, unique Tomcat deployment password.
- Give the Tomcat deployment account only the `manager-script` role required for this workflow.
- Do not expose `/manager` or `/manager/text` to the public internet.
- Restrict SSH and administrative ports to trusted IP addresses.
- Avoid opening Jenkins or Tomcat to `0.0.0.0/0`.
- Prefer HTTPS for externally accessible Jenkins and application endpoints.
- Keep Jenkins, Java, Maven, and Tomcat patched.
- Do not run Tomcat as root in a production-like setup.
- Avoid keeping a long-running Tomcat installation under `/tmp`.
- Back up configuration files before changing them.

## 16. What this project demonstrates

After completing and verifying the full workflow, a student should be able to explain:

- How Git and GitHub manage source code.
- How a GitHub webhook notifies Jenkins.
- How a Jenkins Pipeline checks out source code.
- How Maven compiles and packages a Java web application.
- What a WAR file is and why Tomcat can deploy it.
- How Tomcat Manager's text API supports automated deployment.
- Why Jenkins Credentials should be used for deployment secrets.
- How to troubleshoot connection-refused, HTTP 401, missing credentials, and webhook-trigger problems.
- Why a successful build is different from a successful deployment.

## 17. Improvements to explore

These are suggested next steps, not features confirmed in the captured implementation:

1. Move Tomcat from `/tmp` to a stable installation directory.
2. Create a dedicated Linux service account for Tomcat.
3. Configure Tomcat as a `systemd` service.
4. Use HTTPS for Jenkins and webhook delivery.
5. Restrict Tomcat Manager access to localhost or a trusted private network.
6. Add automated unit tests and meaningful test reports.
7. Add a health-check stage after deployment.
8. Archive the WAR as a Jenkins build artifact.
9. Add deployment rollback/versioning.
10. Separate Jenkins and Tomcat onto different EC2 instances or private network segments.
11. Add monitoring, log rotation, backups, and alerts.
12. Use a dedicated deployment strategy for production rather than treating this single-instance demo as production architecture.

## 18. Quick command reference

| Task | Command |
|---|---|
| Check Java | `java -version` |
| Check Maven | `mvn -version` |
| Find Tomcat users file | `sudo find / -name tomcat-users.xml 2>/dev/null` |
| Find active Tomcat process | `ps -ef \| grep '[o]rg.apache.catalina.startup.Bootstrap'` |
| Check port 8080 | `sudo ss -lntp \| grep 8080` |
| Check port 8081 | `sudo ss -lntp \| grep 8081` |
| Check Tomcat home page locally | `curl -I http://127.0.0.1:8080/` |
| Test Tomcat Manager authentication | `curl -i -u deployer http://127.0.0.1:8080/manager/text/list` |
| Read Tomcat log | `tail -n 80 /tmp/apache-tomcat-9.0.124/logs/catalina.out` |
| Check Tomcat connector | `grep -n 'Connector' /tmp/apache-tomcat-9.0.124/conf/server.xml` |
| Build Maven WAR | `mvn -B clean package` |
| Verify WAR exists | `test -f target/maven-web-application.war` |
| List WAR file | `ls -lh target/maven-web-application.war` |

## 19. Project status and evidence notes

This README was assembled from the two conversation text files supplied with the project. It records the observed configuration, console output, troubleshooting steps, and later user-reported progress. It does not claim that every step was independently re-tested while writing this document.

### Confirmed by the captured console output

- Jenkins checked out the GitHub repository.
- Maven ran `mvn -B clean package`.
- Maven reported `BUILD SUCCESS`.
- The WAR file `target/maven-web-application.war` was created.
- The captured WAR size was approximately `5.1 MB`.
- The pipeline initially failed because credential ID `tomcat-deploy` was missing.
- After the credential was added, the deployment request reached Tomcat but returned HTTP `401`.
- The active Tomcat process in the captured output used `/tmp/apache-tomcat-9.0.124`.
- The Tomcat Manager local API test also returned HTTP `401` at that point.

### Later progress reported in the conversation

- The Tomcat `tomcat-users.xml` path was identified.
- The user reported adding a GitHub webhook and later said the setup was completed.
- The user reported a successful webhook delivery.

### Re-test before claiming a fully verified end-to-end deployment

The supplied logs do not include a final successful Tomcat Manager response (`HTTP 200`), a final successful deployment-stage console output, or the final visual confirmation that a new GitHub commit appeared on the Tomcat page without clicking **Build Now**.

Before presenting this as a fully verified end-to-end CI/CD deployment, perform the test in [Section 13](#13-test-automatic-deployment) and update this section with the date, commit ID, Jenkins build number, and observed result.

---

## Learning note

If you are a student following this guide, do not copy commands blindly. Understand what each command checks, verify the active installation paths on your own machine, and never reuse someone else's IP address, password, or cloud credentials.

**The key lesson:** GitHub triggers Jenkins; Jenkins builds the WAR; Jenkins deploys the WAR to Tomcat; and the deployed application must be checked separately.
