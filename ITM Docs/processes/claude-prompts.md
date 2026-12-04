# Reusable Claude prompts

Prompts kept for repeat use. Merged from `Everyday Commands.md` and `Daily Agenda/Old/Things Remaining` (the UAT release prompt appeared in both; the later, stricter version is kept).

## UAT release from the two working branches

> Note which branch I'm on now. Call it the **origin branch**. It will be either `dev_test_bench_deol` or `kofax-reviewed-rules`.
>
> 1. If the origin branch has uncommitted changes, stop and tell me. Don't stash or discard anything.
> 2. Create a UAT release branch named with today's date. Copy the naming of the existing UAT release branches; check `git branch -a` for the pattern. If a branch with today's date already exists, ask me whether to reuse it or add a suffix.
> 3. Merge both `kofax-reviewed-rules` and `dev_test_bench_deol` into the release branch. Merge the origin branch first, then the other one. If there's a merge conflict, stop and show it to me. Don't resolve it on your own.
> 4. Check out the release branch and deploy to UAT from it using the uat-deploy skill. Apply any pending DB scripts before the images.
> 5. After the deploy finishes, check out the origin branch again (the one I started on, not always `dev_test_bench_deol`). Confirm which branch I'm on and give me a summary of what was merged and deployed.

## Close the UAT release and release to production

> Create a pull request from the UAT release branch with today's date to `UAT`, and approve and merge it. From the `Production` branch, create a production release branch with today's date. Then merge from `dev_test_bench_deol`, `UAT` and the new UAT release branch we created today. Ensure we do not have any Kofax code in it. Then deploy it to AKS Production.

## Plain UAT deploy

> Deploy new changes, if any, to the backend API, frontend web and Python agents. This is only for UAT. Check the commit history for changes, and the Azure folder for deployment files: `C:\Users\ITM-DEOL-PC\source\Github\Onsitelive\Azure\k8s\deploy.ps1`, from this branch.

## ESG invoice truth dataset

> Read all the invoices in `C:\Users\ITM-DEOL-PC\OneDrive - itmagnet.com.au\Desktop\ESG Data Automation\Raw Original Source Data\Additional Invoices` and construct a truth dataset in whatever format you want. For each invoice, give what the ESG data should look like: the reporting category, the original quantity read, the conversion factor applied, the standardised quantity after applying the conversion factor, and any other important information such as line item description and period. Do it for all invoices.
>
> After the task is completed, create a human-readable HTML version for me to read. Use a professional UI, with Tailwind CSS if possible. Make it easy to read, and interactive if possible.
