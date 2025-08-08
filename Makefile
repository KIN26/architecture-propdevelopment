# cat -e -t -v Makefile

GROUPS = fin house sales
ROLES = developer manager product-owner
CLUSTER_ROLES = devops prop-development-admin security-auditor

.PHONY: reset-minikube flush-all init init-namespace init-role-bindings init-service-accounts init-users test-cicd-bot-role test-connection test-developer-role test-devops-role-role test-manager-role test-product-owner-role test-prop-development-admin-role create-policies test-rbac


default: help

help:
	@egrep -h '\s##\s' $(MAKEFILE_LIST) | awk 'BEGIN {FS = ":.*?## "}; {printf "\033[36m  %-30s\033[0m %s\n", $$1, $$2}'

init-namespace: ## Создание неймспейсов
	@for group in $(GROUPS); do \
		kubectl create namespace $$group; \
	done

init-roles: ## Создание ролей
	@kubectl apply -f Task4/roles.yaml

init-role-bindings: ## Создание roles bindings
	@kubectl apply -f Task4/role-bindings.yaml

init-service-accounts: ## Создание service accounts
	@kubectl apply -f Task4/service-accounts.yaml

init-users: ## Создание пользователей
	@mkdir -p tmp-certs
	@for group in $(GROUPS); do \
  		for role in $(ROLES); do \
			openssl genrsa -out tmp-certs/$$role-$$group.key 2048; \
			openssl req -new -key tmp-certs/$$role-$$group.key -out tmp-certs/$$role-$$group.csr -subj "/CN=$$role-$$group@example.com"; \
			openssl x509 -req -in tmp-certs/$$role-$$group.csr -CA ~/.minikube/ca.crt -CAkey ~/.minikube/ca.key -CAcreateserial -out tmp-certs/$$role-$$group.crt -days 365; \
  			kubectl config set-credentials $$role-$$group --client-certificate=tmp-certs/$$role-$$group.crt  --client-key=tmp-certs/$$role-$$group.key; \
  			kubectl config set-context $$role-$$group-context --cluster=minikube --user=$$role-$$group; \
  		done; \
  	done; \
  	for cluster_role in $(CLUSTER_ROLES); do \
		openssl genrsa -out tmp-certs/$$cluster_role.key 2048; \
		openssl req -new -key tmp-certs/$$cluster_role.key -out tmp-certs/$$cluster_role.csr -subj "/CN=$$cluster_role@example.com"; \
		openssl x509 -req -in tmp-certs/$$cluster_role.csr -CA ~/.minikube/ca.crt -CAkey ~/.minikube/ca.key -CAcreateserial -out tmp-certs/$$cluster_role.crt -days 365; \
		kubectl config set-credentials $$cluster_role --client-certificate=tmp-certs/$$cluster_role.crt  --client-key=tmp-certs/$$cluster_role.key; \
		kubectl config set-context $$cluster_role-context --cluster=minikube --user=$$cluster_role; \
	done

test-prop-development-admin-role: ## Тестирование роли prop-development-admin
	kubectl auth can-i '*' '*' --as=prop-development-admin@example.com
	kubectl auth can-i create nodes --as=prop-development-admin@example.com
	kubectl auth can-i delete secrets --as=prop-development-admin@example.com -n kube-system

test-devops-role-role: ## Тестирование роли devops
	kubectl auth can-i list nodes --as=devops@example.com
	kubectl auth can-i get storageclasses --as=devops@example.com
	kubectl auth can-i get secrets --as=devops@example.com -n product-a || True
	kubectl auth can-i create secrets --as=devops@example.com -n default || True

test-product-owner-role:  ## Тестирование роли product-owner
	kubectl auth can-i create deployments --as=product-owner-fin@example.com -n fin
	kubectl auth can-i delete services --as=product-owner-fin@example.com -n fin
	kubectl auth can-i get secrets --as=product-owner-fin@example.com -n fin || True
	kubectl auth can-i list pods --as=product-owner-fin@example.com -n default || True

	kubectl auth can-i create deployments --as=product-owner-house@example.com -n house
	kubectl auth can-i delete services --as=product-owner-house@example.com -n house
	kubectl auth can-i get secrets --as=product-owner-house@example.com -n house || True
	kubectl auth can-i list pods --as=product-owner-house@example.com -n default || True

	kubectl auth can-i create deployments --as=product-owner-sales@example.com -n sales
	kubectl auth can-i delete services --as=product-owner-sales@example.com -n sales
	kubectl auth can-i get secrets --as=product-owner-sales@example.com -n sales || True
	kubectl auth can-i list pods --as=product-owner-sales@example.com -n default || True

test-developer-role: ## Тестирование роли developer
	kubectl auth can-i create configmaps --as=developer-fin@example.com -n fin
	kubectl auth can-i get pods --as=developer-fin@example.com -n fin
	kubectl auth can-i create secrets --as=developer-fin@example.com -n fin || True
	kubectl auth can-i delete services --as=developer-fin@example.com -n fin || True

	kubectl auth can-i create configmaps --as=developer-house@example.com -n house
	kubectl auth can-i get pods --as=developer-house@example.com -n house
	kubectl auth can-i create secrets --as=developer-house@example.com -n house || True
	kubectl auth can-i delete services --as=developer-house@example.com -n house || True

	kubectl auth can-i create configmaps --as=developer-sales@example.com -n sales
	kubectl auth can-i get pods --as=developer-sales@example.com -n sales
	kubectl auth can-i create secrets --as=developer-sales@example.com -n sales || True
	kubectl auth can-i delete services --as=developer-sales@example.com -n sales || True


test-manager-role:  ## Тестирование роли manager
	kubectl auth can-i list deployments --as=manager-fin@example.com -n fin
	kubectl auth can-i get pods --as=manager-fin@example.com -n fin
	kubectl auth can-i create deployments --as=manager-fin@example.com -n fin || True
	kubectl auth can-i delete pods --as=manager-fin@example.com -n fin || True

	kubectl auth can-i list deployments --as=manager-house@example.com -n house
	kubectl auth can-i get pods --as=manager-house@example.com -n house
	kubectl auth can-i create deployments --as=manager-house@example.com -n house || True
	kubectl auth can-i delete pods --as=manager-house@example.com -n house || True

	kubectl auth can-i list deployments --as=manager-sales@example.com -n sales
	kubectl auth can-i get pods --as=manager-sales@example.com -n sales
	kubectl auth can-i create deployments --as=manager-sales@example.com -n sales || True
	kubectl auth can-i delete pods --as=manager-sales@example.com -n sales || True

test-security-auditor-role: ## Тестирование роли security-auditor
	kubectl auth can-i get secrets --as=security-auditor@example.com -n kube-system
	kubectl auth can-i list nodes --as=security-auditor@example.com
	kubectl auth can-i create deployments --as=security-auditor@example.com -n fin || True
	kubectl auth can-i create deployments --as=security-auditor@example.com -n house || True
	kubectl auth can-i create deployments --as=security-auditor@example.com -n sales || True
	kubectl auth can-i delete pods --as=security-auditor@example.com -n default || True

test-cicd-bot-role: ## Тестирование роли cicd-bot
	kubectl auth can-i update deployments --as=system:serviceaccount:fin:cicd-bot-fin -n fin
	kubectl auth can-i create configmaps --as=system:serviceaccount:fin:cicd-bot-fin -n fin
	kubectl auth can-i get secrets --as=system:serviceaccount:fin:cicd-bot-fin -n fin || True
	kubectl auth can-i delete pods --as=system:serviceaccount:fin:cicd-bot-fin -n fin || True

	kubectl auth can-i update deployments --as=system:serviceaccount:house:cicd-bot-house -n house
	kubectl auth can-i create configmaps --as=system:serviceaccount:house:cicd-bot-house -n house
	kubectl auth can-i get secrets --as=system:serviceaccount:house:cicd-bot-house -n house || True
	kubectl auth can-i delete pods --as=system:serviceaccount:house:cicd-bot-house -n house || True

	kubectl auth can-i update deployments --as=system:serviceaccount:sales:cicd-bot-sales -n sales
	kubectl auth can-i create configmaps --as=system:serviceaccount:sales:cicd-bot-sales -n sales
	kubectl auth can-i get secrets --as=system:serviceaccount:sales:cicd-bot-sales -n sales || True
	kubectl auth can-i delete pods --as=system:serviceaccount:sales:cicd-bot-sales -n sales || True


test-rbac: ## Тестирование всех ролей
	@$(MAKE) test-prop-development-admin-role
	@$(MAKE) test-devops-role-role
	@$(MAKE) test-product-owner-role
	@$(MAKE) test-developer-role
	@$(MAKE) test-manager-role
	@$(MAKE) test-security-auditor-role
	@$(MAKE) test-cicd-bot-role


init: ## Задача 4, создание ролей, сервис аккаунтов, пользователей, ролей и role bindings
	@$(MAKE) init-namespace
	@$(MAKE) init-service-accounts
	@$(MAKE) init-users
	@$(MAKE) init-roles
	@$(MAKE) init-role-bindings


flush-all: ## Удалить все ресурсы
	@kubectl delete all --all --all-namespaces


run-services: ## Создание сервисов
	@kubectl run front-end-app --image=nginx --labels role=front-end --expose --port=80
	@kubectl run back-end-api-app --image=nginx --labels role=back-end-api --expose --port=80
	@kubectl run admin-front-end-app --image=nginx --labels role=admin-front-end --expose --port=80
	@kubectl run admin-back-end-api-app --image=nginx --labels role=admin-back-end-api --expose --port=80

create-policies: ## Создание сетевых политик
	@kubectl apply -f Task5/non-admin-api-allow.yaml


test-connection: ## Тесты соединения
	@echo "Checking, front-end -> back-end-api..."
	@kubectl run test-frontend --rm -i --restart=Never --image=alpine --labels role=front-end -- wget -qO- --timeout=2 http://back-end-api-app > /dev/null 2>&1 && echo "ALLOWED" || echo "BLOCKED"
	@echo "Checking, front-end -> admin-back-end-api..."
	@kubectl run test-frontend --rm -i --restart=Never --image=alpine --labels role=front-end -- wget -qO- --timeout=2 http://admin-back-end-api-app > /dev/null 2>&1 && echo "ALLOWED" || echo "BLOCKED"
	@echo "Checking, admin-front-end -> admin-back-end-api..."
	@kubectl run test-admin-frontend --rm -i --restart=Never --image=alpine --labels role=admin-front-end -- wget -qO- --timeout=2 http://admin-back-end-api-app > /dev/null 2>&1 && echo "ALLOWED" || echo "BLOCKED"
	@echo "Checking, admin-front-end -> back-end-api..."
	@kubectl run test-admin-frontend --rm -i --restart=Never --image=alpine --labels role=admin-front-end -- wget -qO- --timeout=2 http://back-end-api-app > /dev/null 2>&1 && echo "ALLOWED" || echo "BLOCKED"

reset-minikube: ## Перезагрузка minikube
	@minikube stop
	@minikube delete
	@minikube start --network-plugin=cni --cni=calico