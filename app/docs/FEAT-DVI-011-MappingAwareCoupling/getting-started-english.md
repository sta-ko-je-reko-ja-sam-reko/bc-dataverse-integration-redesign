# FEAT-DVI-011 - Mapping-Aware Coupling

## Coupling actions follow the page's mapping

When a Business Central table is synchronized with more than one Dataverse table, for example customers with
accounts and with contacts, the coupling actions on a page now work with the mapping that the page shows:

- **Create in Dataverse** creates the record in the page's Dataverse table, for every selected record that isn't
  coupled yet. The creation runs in the background; follow it in the synchronization log.
- **Delete Coupling** removes the couplings of the selected records: right away for one record, in the background
  for several.
- **Match-Based Coupling** asks for the matching criteria of the page's mapping and then couples the selected records
  that aren't coupled yet: right away for one record, in the background for several.
- **Set Up Coupling** lets you pick the Dataverse record to couple from the page's Dataverse table, and then asks
  whether to synchronize the record now.

A record is coupled to one Dataverse record at a time. Coupling it again through another mapping replaces its
coupling.

To couple or uncouple all records of a mapping at once, use **Match-Based Coupling** or **Delete Couplings** on
**Integration Table Mappings**; they run in the background.
