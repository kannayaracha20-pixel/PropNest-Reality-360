List<CronTrigger> existing = [SELECT Id FROM CronTrigger WHERE CronJobDetail.Name = :LeadScoringScheduler.JOB_NAME];
if (existing.isEmpty()) {
    Id jobId = LeadScoringScheduler.scheduleNightly();
    System.debug('Scheduled LeadScoringScheduler with Job Id: ' + jobId);
} else {
    System.debug('LeadScoringScheduler already scheduled: ' + existing[0].Id);
}