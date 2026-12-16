# Hướng dẫn Mẫu Triển khai CI/CD & Kubernetes GitOps (DNT Group)

```text
Dev push GitLab (main)
  → Jenkins (Build Docker Image + Push Docker Hub)
  → Jenkins cập nhật image tag vào k8s-gitops (GIT_ASKPASS)
  → ArgoCD tự động Sync
  → Kubernetes Cluster rollout Pod mới
```

---

## 1. Chuẩn bị Hạ tầng dùng chung (Làm 1 lần cho mỗi dự án mới)

Trước khi viết manifest, kiểm tra trên server K8s (`kubectl`):

1. **Kiểm tra tài nguyên & Port NodePort chưa sử dụng:**
   ```bash
   kubectl get nodes
   kubectl get svc -A | grep -oE '500[0-9]{2}' | sort -u
   ```
   Chọn một port chưa trùng (ví dụ `50025`, `50026`, ...) nếu muốn mở thêm NodePort dự phòng cho môi trường test.

2. **PostgreSQL dùng chung (Tạo Database riêng cho dự án):**
   Cụm đang chạy PostgreSQL dùng chung tại `postgres-service.default.svc.cluster.local:5432`. **Không tạo pod Postgres mới**, chỉ tạo **database riêng** bên trong:
   ```bash
   kubectl exec -n default deploy/postgres -- psql -U postgres -c "CREATE DATABASE <ten_db_du_an>;"
   kubectl exec -n default deploy/postgres -- psql -U postgres -lqt | grep <ten_db_du_an>
   ```

3. **MinIO dùng chung (Dùng Bucket riêng cho dự án):**
   Cụm đang chạy MinIO dùng chung tại `http://minio.minio.svc.cluster.local:9000`. Mỗi dự án cấu hình biến môi trường `MINIO_BUCKET=<ten-du-an>-files` riêng để tách dữ liệu (tạo sẵn trên MinIO Console hoặc để backend tự `makeBucket` khi khởi tạo/upload).

4. **Tên miền (DNS / DuckDNS):**
   - Nếu dùng domain công ty (`*.helix.vn`, `*.phuchoangmai.xyz`, `*.dnt.group`): yêu cầu quản trị DNS trỏ bản ghi `A` về IP public của server.
   - Nếu dựng nhanh / SIT không cần chờ DNS admin: tạo subdomain trên `duckdns.org` (ví dụ `<ten-du-an>.duckdns.org`) trỏ về IP public của cụm.

---

## 2. Cấu hình trong Repo Ứng dụng (Backend & Frontend)

### 2.1. Backend (Java 17 / Spring Boot)

#### `Dockerfile`
Dùng multi-stage build và **bắt buộc thêm `-B -ntp`** (`--no-transfer-progress`) để tắt log tải từng file `.jar` làm ngập log Jenkins:

```dockerfile
FROM maven:3.9-eclipse-temurin-17-alpine AS build
WORKDIR /app
COPY pom.xml .
RUN mvn dependency:go-offline -B -ntp
COPY src ./src
RUN mvn clean package -DskipTests -B -ntp

FROM eclipse-temurin:17-jre-alpine
WORKDIR /app
COPY --from=build /app/target/*.jar app.jar
EXPOSE 8080
ENTRYPOINT ["java", "-jar", "app.jar"]
```

> Lưu ý: Đảm bảo backend có endpoint `/actuator/health` (hoặc `/health`) để Kubernetes gắn `readinessProbe` và `livenessProbe`.

#### `Jenkinsfile` (Đặt ở thư mục gốc repo Backend)
Không gọi `mvn` trực tiếp trên Jenkins host (vì Jenkins container không cài sẵn `mvn`), mà build hoàn toàn bên trong `docker build`:

```groovy
pipeline {
    agent any

    environment {
        APP_NAME       = '<ten-app>-be'
        DOCKER_IMAGE   = "kiakitakk/${APP_NAME}"
        KUSTOMIZE_FILE = 'apps/<ten-du-an>/backend/overlays/sit/kustomization.yaml'
        DOCKER_CRED_ID = 'docker-hub-kiakitakk'
        GITOPS_CRED_ID = 'gitlab-token'
        GITOPS_BRANCH  = 'main'
    }

    stages {
        stage('Checkout') {
            steps { checkout scm }
        }

        stage('Build Docker Image') {
            steps {
                script {
                    def branchName = (env.BRANCH_NAME ?: 'main').replaceAll('/', '-')
                    env.IMAGE_TAG = "${branchName}-${env.BUILD_NUMBER}"
                    sh "docker build -t ${DOCKER_IMAGE}:${env.IMAGE_TAG} ."
                }
            }
        }

        stage('Push to Docker Hub') {
            steps {
                withCredentials([usernamePassword(
                    credentialsId: DOCKER_CRED_ID,
                    usernameVariable: 'DOCKER_USER',
                    passwordVariable: 'DOCKER_PASS'
                )]) {
                    sh """
                        echo "\$DOCKER_PASS" | docker login -u "\$DOCKER_USER" --password-stdin
                        docker push ${DOCKER_IMAGE}:${env.IMAGE_TAG}
                        docker logout
                    """
                }
            }
        }

        stage('Update GitOps') {
            steps {
                withCredentials([usernamePassword(
                    credentialsId: GITOPS_CRED_ID,
                    usernameVariable: 'GIT_USER',
                    passwordVariable: 'GIT_TOKEN'
                )]) {
                    sh '''
                        rm -rf gitops-tmp git-askpass.sh
                        printf '#!/bin/sh\ncase "$1" in\n  *Username*) echo "$GIT_USER" ;;\n  *) echo "$GIT_TOKEN" ;;\nesac\n' > git-askpass.sh
                        chmod +x git-askpass.sh
                        GIT_ASKPASS="$PWD/git-askpass.sh" git clone https://git.dnt.group/k8s/k8s-gitops.git gitops-tmp
                        cd gitops-tmp
                        yq e ".images[0].newTag = \\"$IMAGE_TAG\\"" -i "$KUSTOMIZE_FILE"
                        git config user.email "jenkins@phuchoangmai.xyz"
                        git config user.name "Jenkins CI"
                        git add "$KUSTOMIZE_FILE"
                        git diff --cached --quiet || git commit -m "ci: update $APP_NAME to $IMAGE_TAG"
                        GIT_ASKPASS="$PWD/../git-askpass.sh" git push origin "$GITOPS_BRANCH"
                        cd ..
                        rm -rf gitops-tmp git-askpass.sh
                    '''
                }
            }
        }
    }

    post {
        success {
            echo "✅ Build thành công: ${DOCKER_IMAGE}:${env.IMAGE_TAG}"
            echo "⏳ ArgoCD sẽ tự Sync trong vài phút..."
        }
        failure { echo "❌ Build thất bại! Xem log ở trên." }
        always  { sh "docker rmi ${DOCKER_IMAGE}:${env.IMAGE_TAG} || true" }
    }
}
```

---

### 2.2. Frontend (React / Vite + Nginx)

#### `nginx.conf`
Proxy `/api/` sang Service `backend` trong cùng namespace để FE và BE dùng chung origin (tránh rắc rối CORS):

```nginx
server {
    listen 80;
    root /usr/share/nginx/html;
    index index.html;

    location / {
        try_files $uri $uri/ /index.html;
    }

    location /api/ {
        proxy_pass http://backend:8080/api/;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $remote_addr;
    }
}
```

#### `Dockerfile`
```dockerfile
FROM node:22-alpine AS build
WORKDIR /app
COPY package.json package-lock.json* ./
RUN npm ci --no-audit --no-fund --silent
COPY . .
# Nếu cần biến build-time (ví dụ môi trường SIT), khai báo ARG/ENV ở đây:
# ARG VITE_DEV_QUICK_LOGIN=false
# ENV VITE_DEV_QUICK_LOGIN=$VITE_DEV_QUICK_LOGIN
RUN npm run build

FROM nginx:alpine
COPY --from=build /app/dist /usr/share/nginx/html
COPY nginx.conf /etc/nginx/conf.d/default.conf
EXPOSE 80
```

#### `Jenkinsfile` (Đặt ở thư mục gốc repo Frontend)
Giống hệt `Jenkinsfile` Backend, chỉ đổi 3 biến ở block `environment`:
```groovy
APP_NAME       = '<ten-app>-fe'
DOCKER_IMAGE   = "kiakitakk/${APP_NAME}"
KUSTOMIZE_FILE = 'apps/<ten-du-an>/frontend/overlays/sit/kustomization.yaml'
```

---

## 3. Cấu trúc Manifest trong `k8s-gitops`

Tạo bộ thư mục sau trong repo `k8s-gitops`:

```text
k8s-gitops/
├── namespaces/<ten-du-an>.yaml
├── argocd/applications/<ten-du-an>.yaml
└── apps/<ten-du-an>/
    ├── kustomization.yaml
    ├── backend/
    │   ├── base/
    │   │   ├── kustomization.yaml
    │   │   ├── deployment.yaml
    │   │   ├── service.yaml        # Đặt name: backend (khớp nginx.conf)
    │   │   └── secret.yaml         # Không commit secret thật nếu repo public
    │   └── overlays/sit/
    │       └── kustomization.yaml  # Chứa images[0].newTag cho Jenkins cập nhật
    └── frontend/
        ├── base/
        │   ├── kustomization.yaml
        │   ├── deployment.yaml
        │   ├── service.yaml        # ClusterIP + NodePort dự phòng
        │   └── ingress.yaml        # Host domain + cert-manager letsencrypt-prod
        └── overlays/sit/
            └── kustomization.yaml  # Chứa images[0].newTag cho Jenkins cập nhật
```

### Mẫu các file cốt lõi

1. **`apps/<ten-du-an>/kustomization.yaml`:**
   ```yaml
   apiVersion: kustomize.config.k8s.io/v1beta1
   kind: Kustomization
   resources:
   - backend/overlays/sit
   - frontend/overlays/sit
   ```

2. **`apps/<ten-du-an>/backend/overlays/sit/kustomization.yaml`:**
   ```yaml
   apiVersion: kustomize.config.k8s.io/v1beta1
   kind: Kustomization
   namespace: <ten-du-an>
   resources:
   - ../../base

   images:
   - name: kiakitakk/<ten-app>-be
     newTag: "main-1"
   ```

3. **`apps/<ten-du-an>/backend/base/service.yaml`:**
   ```yaml
   apiVersion: v1
   kind: Service
   metadata:
     name: backend
     namespace: <ten-du-an>
   spec:
     type: ClusterIP
     ports:
       - name: http
         port: 8080
         targetPort: 8080
     selector:
       app: <ten-app>-backend
   ```

4. **`apps/<ten-du-an>/backend/base/secret.yaml` (Điền giá trị thực tế khi deploy trên cluster nội bộ):**
   ```yaml
   apiVersion: v1
   kind: Secret
   metadata:
     name: <ten-app>-backend-secret
     namespace: <ten-du-an>
   type: Opaque
   stringData:
     DB_PASSWORD: "<DB_PASSWORD>"
     MINIO_SECRET_KEY: "<MINIO_SECRET_KEY>"
     JWT_SECRET: "<JWT_SECRET_32_CHARS_MIN>"
   ```

5. **`apps/<ten-du-an>/frontend/base/ingress.yaml`:**
   ```yaml
   apiVersion: networking.k8s.io/v1
   kind: Ingress
   metadata:
     name: <ten-app>-ingress
     namespace: <ten-du-an>
     annotations:
       cert-manager.io/cluster-issuer: letsencrypt-prod
       nginx.ingress.kubernetes.io/ssl-redirect: "false"
       nginx.ingress.kubernetes.io/proxy-body-size: "100m"
   spec:
     ingressClassName: nginx
     rules:
       - host: <ten-domain>
         http:
           paths:
             - path: /
               pathType: Prefix
               backend:
                 service:
                   name: <ten-app>-frontend-svc
                   port:
                     number: 80
     tls:
       - hosts:
           - <ten-domain>
         secretName: <ten-domain-tls>
   ```

6. **`argocd/applications/<ten-du-an>.yaml`:**
   ```yaml
   apiVersion: argoproj.io/v1alpha1
   kind: Application
   metadata:
     name: <ten-du-an>
     namespace: argocd
   spec:
     project: products
     source:
       repoURL: https://git.dnt.group/k8s/k8s-gitops
       targetRevision: HEAD
       path: apps/<ten-du-an>
     destination:
       server: https://kubernetes.default.svc
       namespace: <ten-du-an>
     syncPolicy:
       automated:
         prune: true
         selfHeal: true
       syncOptions:
       - CreateNamespace=true
   ```

---

## 4. Tạo Job trên Jenkins & Kích hoạt ArgoCD

1. **Tạo 2 job trên Jenkins (`https://jenkins.phuchoangmai.xyz`):**
   - **New Item** → nhập tên (`<ten-app>-backend`, `<ten-app>-frontend`) → chọn **Pipeline** → **OK**.
   - **Pipeline → Definition:** `Pipeline script from SCM` → **SCM:** `Git`.
   - **Repository URL:** URL repo GitLab tương ứng.
   - **Credentials:** `gitlab-token` | **Branch Specifier:** `*/main` | **Script Path:** `Jenkinsfile`.
   - **Save** → bấm **Build Now** để đẩy image đầu tiên (`main-1`) lên Docker Hub và cập nhật `k8s-gitops`.

2. **Đăng ký Application trên ArgoCD (chỉ làm 1 lần đầu):**
   ```bash
   kubectl apply -f argocd/applications/<ten-du-an>.yaml
   ```
   Nếu cần ép ArgoCD sync ngay (không đợi chu kỳ poll 3 phút):
   ```bash
   kubectl annotate application <ten-du-an> -n argocd argocd.argoproj.io/refresh=hard --overwrite
   ```

3. **Kiểm tra sau triển khai:**
   ```bash
   kubectl get application -n argocd <ten-du-an>
   kubectl get pods,svc,ingress -n <ten-du-an>
   curl -I https://<ten-domain>
   curl -i https://<ten-domain>/api/auth/me
   ```

---

## 5. Xử lý Lỗi Thường gặp (Troubleshooting)

| Triệu chứng | Nguyên nhân | Cách khắc phục |
|---|---|---|
| `mvn: not found` hoặc `npm: not found` trên Jenkins | Jenkins agent không cài sẵn Maven/Node trên host | Bỏ các stage `sh 'mvn ...'` / `sh 'npm ...'` trên host; build trực tiếp qua `docker build` |
| Log Jenkins dài hàng trăm KB `Downloading from central` | Maven in tiến trình tải từng `.jar` | Thêm cờ `-B -ntp` (`--no-transfer-progress`) vào các lệnh `mvn` trong `Dockerfile` |
| `warning: invalid credential line: get` / `Access denied` ở bước `Update GitOps` | Dùng `git -c credential.helper` bị chèn tham số `get` hoặc Groovy nội suy sai `$GIT_TOKEN` | Dùng `sh ''' ... '''` (nháy đơn) kết hợp script `GIT_ASKPASS` như mẫu mục 2.1 |
| Pod mới ở trạng thái `ImagePullBackOff` | ArgoCD sync trước khi Jenkins build xong tag đầu tiên | Chạy **Build Now** trên Jenkins để push image lên Docker Hub, pod sẽ tự pull lại |
| Gọi `/api/...` trả `502 Bad Gateway` | Tên Service backend trong K8s khác với `proxy_pass` trong `nginx.conf` | Đặt tên Service backend là `backend` (khớp `http://backend:8080/api/`) |
| Đăng nhập không được dù backend `Running` | Chưa có tài khoản admin trong DB mới | Kiểm tra `BOOTSTRAP_ADMIN_USERNAME` / `BOOTSTRAP_ADMIN_PASSWORD` trong env Deployment |
