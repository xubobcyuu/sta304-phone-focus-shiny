# Posit Connect Cloud deployment

**Live website:** https://01a21f77-718f-3d54-2752-adce2203e5c0.share.connect.posit.cloud/

Status: published and verified on 28 November 2026. Separate private/incognito access and interactive filtering were successful without a Posit login. The group confirmed that recording the link in README is the required submission step.

Source repository: https://github.com/xubobcyuu/sta304-phone-focus-shiny

The steps below document how to maintain or reproduce the deployment.

1. Sign in at https://connect.posit.cloud with the group-authorized GitHub account.
2. Publish a Shiny for R application from the release repository, branch `main`, primary file `app.R`.
3. A free GitHub-backed deployment requires a public source repository. Use the prepared release only; the original private group repository also contains administrative and source files that are not needed for publication.
4. Include `manifest.json`, generated with rsconnect from the actual package library. Cloud's supported runtime is selected separately from local validation; confirm the actual hosted build succeeds.
5. Wait for a successful build and startup. Keep the build log if anything fails.
6. Open the public URL without a signed-in Posit session. Verify both graph tabs, all course-load groups, variable and axis changes, colours, count labels and About content.
7. Put the verified public URL prominently in README.md. Use the course's actual submission entry and retain the confirmation.

Official instructions: https://docs.posit.co/connect-cloud/how-to/r/shiny-r.html

The release CSV excludes studentID and preserves the original eight other columns. Publication of this specific package was approved on 28 November 2026. The public source repository is `xubobcyuu/sta304-phone-focus-shiny`; the old group repository remains private.
