# FEAT-DVI-014 - Background Coupling of Selections

## Coupling many records at once no longer blocks the page

When you select several records on a list, for example customers, and choose **Delete Coupling** or
**Match-Based Coupling**, Business Central now schedules the work as a background job and tells you so. You can keep
working; follow the job in the synchronization log of the page's mapping.

For a single record, both actions still run right away, so you see the result immediately.
