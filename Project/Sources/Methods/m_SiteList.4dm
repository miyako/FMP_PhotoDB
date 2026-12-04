// menu bar: 現場一覧
// Menu item methods run in the process of the frontmost window (or in the
// idle process 1 when every window is closed). They must NOT hop through
// CALL WORKER(1; …): while a form is displayed, worker 1 is busy in its own
// DIALOG loop and the queued message would never run -- a silent deadlock
// (4dstartup skill, "A second window"). Open the window directly instead;
// from a displayed form it is a nested DIALOG, from idle process 1 it is a
// fresh window in the process that owns the installed menu bar.

OpenWindow("SiteList"; "現場一覧"; New object(); False)
