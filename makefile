push-all:
	@read -p "Enter the branch name to push (leave empty to push current branch): " branch_to_push; \
	if [ -z "$$branch_to_push" ]; then \
		echo "Pushing current branch to origin and codeaddict..."; \
		git push origin; \
		git push codeaddict; \
	else \
		echo "Pushing branch '$$branch_to_push' to origin and codeaddict..."; \
		git push origin "$$branch_to_push"; \
		git push codeaddict "$$branch_to_push"; \
	fi;