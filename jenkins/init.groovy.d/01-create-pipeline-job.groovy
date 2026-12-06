import jenkins.model.*
import org.jenkinsci.plugins.workflow.job.WorkflowJob
import org.jenkinsci.plugins.workflow.cps.CpsScmFlowDefinition
import hudson.plugins.git.GitSCM
import hudson.plugins.git.BranchSpec
import hudson.plugins.git.UserRemoteConfig

def instance = Jenkins.get()
def jobName = "revamp-microservices-cicd"

if (instance.getItem(jobName) == null) {
    def scm = new GitSCM(
        [new UserRemoteConfig("https://github.com/codebyshankarthedev/revamp-intern-devops-task.git", null, null, null)],
        [new BranchSpec("*/main")],
        false,
        Collections.emptyList(),
        null,
        null,
        Collections.emptyList()
    )
    def job = instance.createProject(WorkflowJob, jobName)
    job.setDefinition(new CpsScmFlowDefinition(scm, "Jenkinsfile"))
    job.save()
    println("[init.groovy.d] Created SCM Pipeline job: ${jobName}")
}
