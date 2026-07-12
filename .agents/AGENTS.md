# Ilmen Framework Agent Rules

These rules govern the behavior of all agents operating within this workspace.

## 🛠 New Skill Sync & Push Rule / Regra de Sincronização de Novas Skills

Whenever a new skill is created, discovered, or added during a task:
Sempre que uma nova skill for criada, descoberta ou adicionada durante uma tarefa:

1. **Prompt for Confirmation / Confirmar com o Usuário:** 
   - Ask the user if the new skill should be installed/shared in this centralized configuration repository (`ai-agents-config/skills/`).
   - Pergunte ao usuário se a nova skill deve ser instalada/compartilhada neste repositório de configuração centralizado (`ai-agents-config/skills/`).

2. **Sync, Commit & Push / Sincronizar, Commitar e Fazer Push:**
   - If the user approves, copy or place the new skill folder inside `ai-agents-config/skills/<skill-name>/`.
   - Se o usuário aprovar, copie ou coloque a pasta da nova skill dentro de `ai-agents-config/skills/<skill-name>/`.
   - Run the setup/sync script `./setup.sh` to ensure it is symlinked across all local tools.
   - Execute o script de sincronização `./setup.sh` para garantir que ela seja vinculada (symlink) em todas as ferramentas locais.
   - Stage the changes, commit, and push the repository to keep the remote configuration up to date.
   - Adicione as alterações no git, faça o commit e o push do repositório para manter a configuração remota atualizada.
   
   Example commands / Exemplo de comandos:
   ```bash
   git add ai-agents-config/skills/<skill-name>
   git commit -m "feat(skills): add <skill-name> skill"
   git push
   ```
