# Static Site Server

A Linux-based static website hosting project demonstrating Nginx configuration and automated deployment using Bash, rsync, and SSH. Website files are transferred from a source server to a remote web server using a dedicated deployment user with restricted permissions.

## Project Page

Project URL: https://roadmap.sh/projects/static-site-server

## Features

- Static website hosting using Nginx.
- Automated website deployment using a Bash script and rsync.
- Secure remote connection using SSH key-based authentication.
- Dedicated deployment user without sudo privileges.
- Configurable remote connection settings through environment variables.
- Dry-run mode to preview deployment changes before applying them.
- Automatic source directory resolution relative to the deployment script.
- Validation of required dependencies and deployment configuration.
- Source directory and file accessibility checks before deployment.
- Restricted Nginx access to website files using filesystem permissions and ACLs.
- SELinux configuration to allow Nginx to serve website content.

## Requirements

### Source Server

- Linux operating system.
- Bash.
- rsync.
- OpenSSH client.
- find.
- SSH private key available on the source server, with the corresponding public key authorized on the remote web server.

### Remote Web Server

- AlmaLinux or a compatible Linux distribution.
- Nginx installed and configured to serve the static website.
- OpenSSH server enabled and running.
- rsync installed.
- Dedicated deployment user with SSH key-based authentication.
- Destination directory configured with appropriate ownership and permissions.
- SELinux configured to allow Nginx to access website content (when SELinux is enabled).

## Project Structure

```text
static-site-server/
├── deploy/
│   └── deploy.sh
├── site/
│   └── index.html
├── .gitignore
├── LICENSE
└── README.md
```

## Usage

### 1. Clone the Repository

```bash
git clone https://github.com/bahare-ehsani/static-site-server.git
cd static-site-server
```

### 2. Prepare the Remote Web Server

Before deploying the website, prepare the remote server:

1. Install and configure Nginx.
2. Create a dedicated deployment user without sudo privileges.
3. Configure SSH key-based authentication for the deployment user.
4. Install rsync on the remote server.
5. Create the website destination directory.
6. Configure directory ownership and permissions to allow the deployment user to write website files and Nginx to read them.
7. Configure the appropriate SELinux file context when SELinux is enabled.
8. Configure the firewall to allow the required HTTP and SSH traffic.

The deployment user should only have the permissions required to update website files. Nginx should have read-only access to the website content.

### 3. Configure SSH Authentication

Generate an SSH key pair on the source server if one does not already exist:

```bash
mkdir -p ~/.ssh && chmod 700 ~/.ssh
ssh-keygen -t ed25519 -f ~/.ssh/static_site_deploy_key
```

Install the public key for the remote deployment user:

```bash
ssh-copy-id -i ~/.ssh/static_site_deploy_key.pub deploy@SERVER_IP
```

Verify the SSH connection:

```bash
ssh -i ~/.ssh/static_site_deploy_key deploy@SERVER_IP
```

The deployment script expects the private key at:

```text
~/.ssh/static_site_deploy_key
```

### 4. Configure Deployment Variables

Set the remote server connection details using environment variables:

| Variable | Description |
|---|---|
| `REMOTE_HOST` | IP address or hostname of the remote web server |
| `REMOTE_USER` | SSH deployment username |
| `REMOTE_DIR` | Destination directory for website files |

Replace the example values with the appropriate remote server details.

### 5. Preview Deployment Changes

The script runs in dry-run mode by default. You can explicitly specify `--dry-run` to preview changes without modifying the remote website.

```bash
REMOTE_HOST="SERVER_IP" \
REMOTE_USER="deploy" \
REMOTE_DIR="/var/www/static-site/" \
./deploy/deploy.sh --dry-run
```

Review the output before applying the deployment.

### 6. Deploy the Website

After reviewing the dry-run output, execute the deployment:

```bash
REMOTE_HOST="SERVER_IP" \
REMOTE_USER="deploy" \
REMOTE_DIR="/var/www/static-site/" \
./deploy/deploy.sh --apply
```

The script validates its dependencies, deployment configuration, source directory, file accessibility, and SSH private key before starting the deployment.

The deployment uses rsync to transfer website files to the remote server. Files removed from the source directory are not automatically deleted from the destination.

### 7. Verify the Website

Check the HTTP response from the remote server:

```bash
curl -I http://SERVER_IP
```

A successful deployment should return an HTTP `200 OK` response.

## Compatibility / Environment

- AlmaLinux 10.2 (tested on both source and remote servers)
- Nginx 1.30.8 (remote web server)
- Bash
- rsync
- OpenSSH
- SELinux (Enforcing, remote web server)
- firewalld (remote web server)
- Static HTML website

## Project Status

Successfully deployed and tested on a remote AlmaLinux server. The website is served by Nginx, and deployment is performed using a dedicated SSH deployment user and rsync.

The deployment script has been tested in both dry-run and apply modes, and the website's HTTP response has been verified successfully.

## Future Improvements

- Add deployment logging and reporting.
- Implement optional rollback support for previous deployments.
- Add automated deployment validation checks.

## License

This project is licensed under the MIT License.

See the [LICENSE](LICENSE) file for details.
