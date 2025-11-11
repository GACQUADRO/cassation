#!/bin/bash

set -e


# Le nom de l'organisation GitHub à synchroniser.
GITHUB_ORG_NAME="Cour-de-cassation"

# Configuration de l'instance GitLab.
GITLAB_URL="http://web"
GITLAB_API_URL="${GITLAB_URL}/api/v4"
GITLAB_PRIVATE_TOKEN="<VOTRE_GITLAB_PERSONAL_ACCESS_TOKEN>" # IMPORTANT : Ce token doit être remplacé.
GITLAB_NAMESPACE_NAME="root"
GITLAB_NAMESPACE_ID="1"


get_gitlab_project_id() {
    local project_path="$1"
    local encoded_path
    encoded_path=$(echo -n "$project_path" | jq -sRr @uri)
    
    local response
    response=$(curl --silent --location \
                  --header "PRIVATE-TOKEN: ${GITLAB_PRIVATE_TOKEN}" \
                  "${GITLAB_API_URL}/projects/${encoded_path}")
    
    if echo "$response" | grep -q '"id"'; then
        echo "$response" | jq -r '.id'
    fi
}

create_gitlab_project() {
    local project_name="$1"
    local namespace_id="$2"
    local github_url="$3"
    
    local response
    response=$(curl --silent --request POST \
                    --header "PRIVATE-TOKEN: ${GITLAB_PRIVATE_TOKEN}" \
                    --header "Content-Type: application/json" \
                    --data "{\"name\": \"${project_name}\", \"path\": \"${project_name}\", \"namespace_id\": \"${namespace_id}\", \"visibility\": \"public\", \"import_url\": \"${github_url}\"}" \
                    "${GITLAB_API_URL}/projects")

    if echo "$response" | grep -q '"id"'; then
        echo "$response" | jq -r '.id'
    else
        echo "  ERREUR: Impossible de créer le projet '${project_name}'. Réponse de l'API: $(echo "$response" | jq -c .)" >&2
        return 1
    fi
}

echo "-----------------------------------------------------"
echo "Lancement de la synchronisation des miroirs - $(date)"
echo "Organisation ciblée : ${GITHUB_ORG_NAME}"
echo "-----------------------------------------------------"


repo_list=$(curl --silent "https://api.github.com/orgs/${GITHUB_ORG_NAME}/repos?per_page=100" | jq -r '.[].full_name')

if [[ -z "$repo_list" ]]; then
  echo "ERREUR: Impossible de récupérer la liste des dépôts depuis GitHub." >&2
  exit 1
fi

for repo_full_name in $repo_list; do
    repo_name=$(basename "${repo_full_name}")
    gitlab_project_path="${GITLAB_NAMESPACE_NAME}/${repo_name}"
    
    echo -n "Traitement du dépôt '${repo_name}'... "

    project_id=$(get_gitlab_project_id "${gitlab_project_path}")

    if [[ -z "$project_id" ]]; then
        echo "n'existe pas."
        echo -n "  -> Création et configuration du miroir... "
        github_url="https://github.com/${repo_full_name}.git"
        new_project_id=$(create_gitlab_project "${repo_name}" "${GITLAB_NAMESPACE_ID}" "${github_url}")
        if [[ -n "$new_project_id" ]]; then
            echo "OK (ID: ${new_project_id})."
        else
            echo "ÉCHEC."
        fi
    else
        echo "existe déjà (ID: ${project_id}). On passe."
    fi
done

echo "-----------------------------------------------------"
echo "Synchronisation terminée."
echo "-----------------------------------------------------"