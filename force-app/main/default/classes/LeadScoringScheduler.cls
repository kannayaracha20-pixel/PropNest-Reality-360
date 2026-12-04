public class LeadScoringScheduler implements Schedulable {
    public static final String JOB_NAME = 'PropNest Nightly Lead Scoring 01:00 IST';
    public static final String CRON_0100_IST = '0 0 1 * * ?';
    public void execute(SchedulableContext sc) { Database.executeBatch(new LeadScoringBatch(), 200); }
    public static String scheduleNightly() { return System.schedule(JOB_NAME, CRON_0100_IST, new LeadScoringScheduler()); }
}