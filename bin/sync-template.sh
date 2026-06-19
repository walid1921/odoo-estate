git remote add template git@bitbucket.org:kskagentur/odoo-template.git
git fetch template
git checkout -b sync/template-$(date +%Y-%m-%d)
git merge template/main --no-ff -m "chore: sync template"
git push -u origin HEAD

git checkout main
git pull origin main
git merge --ff-only sync/template-$(date +%Y-%m-%d)
git push origin main
git branch -d sync/template-$(date +%Y-%m-%d)
git push origin --delete sync/template-$(date +%Y-%m-%d)