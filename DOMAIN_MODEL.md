# Domain Model

## Invariantes multi-tenant SB-023.1

Las entidades institucionales contienen `organizationId` obligatorio e inmutable. Toda relaciÃ³n institucional conserva el mismo tenant en dominio, repository y FK compuesta `(organization_id, id)`.

Incluye Organization/Settings/Membership, Club/Category/Team, Person/Player, Season/Roster/RosterMembership, Match/Convocation, ControlTableSession/ControlTableTeam, PublicMatchSnapshot/PublicMatchEvent/LiveMatchFeed, RemoteSyncSession/PendingSyncOperation/SyncConflict y AuditEntry. `RosterMembership` continÃºa siendo la fuente de verdad de pertenencia.
