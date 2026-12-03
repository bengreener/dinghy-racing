-- v20265.11.1
USE dinghy_racing;

-- clear existing data
DELETE FROM entry_laps;
DELETE FROM lap;
DELETE FROM signed_up;
DELETE FROM embedded_race_hosts;
DELETE FROM direct_race;
DELETE FROM embedded_race;
DELETE FROM race;
DELETE FROM entry;
DELETE FROM fleet_dinghy_classes;
DELETE FROM fleet;
DELETE FROM dinghy;
DELETE FROM dinghy_class;
DELETE FROM competitor;

-- create testing data
INSERT INTO competitor (id, name, version) VALUES (1, "Chris Marshall", 0);
INSERT INTO competitor (id, name, version) VALUES (2, "Sarah Pascal", 0);
INSERT INTO competitor (id, name, version) VALUES (3, "Jill Myer", 0);
INSERT INTO competitor (id, name, version) VALUES (4, "Lou Screw", 0);
INSERT INTO competitor (id, name, version) VALUES (5, "Liu Bao", 0);
INSERT INTO competitor (id, name, version) VALUES (6, "Owain Davies", 0);

INSERT INTO dinghy_class (id, name, crew_size, portsmouth_number, external_name, version) VALUES (1, "Scorpion", 2, 1043, null, 0);
INSERT INTO dinghy_class (id, name, crew_size, portsmouth_number, external_name, version) VALUES (2, "Graduate", 2, 1110, "GRADUATE", 0);
INSERT INTO dinghy_class (id, name, crew_size, portsmouth_number, external_name, version) VALUES (3, "Comet", 1, 1210, null, 0);

INSERT INTO fleet (id, name, version) VALUES (1, "Scorpion", 0);
INSERT INTO fleet (id, name, version) VALUES (2, "Graduate", 0);
INSERT INTO fleet (id, name, version) VALUES (3, "Comet", 0);
INSERT INTO fleet (id, name, version) VALUES (4, "Handicap", 0);

INSERT INTO fleet_dinghy_classes (fleet_id, dinghy_classes_id) VALUES (1, 1);
INSERT INTO fleet_dinghy_classes (fleet_id, dinghy_classes_id) VALUES (2, 2);
INSERT INTO fleet_dinghy_classes (fleet_id, dinghy_classes_id) VALUES (3, 3);

INSERT INTO dinghy (id, sail_number, dinghy_class_id, version) VALUES (1, "1234", 1, 0);
INSERT INTO dinghy (id, sail_number, dinghy_class_id, version) VALUES (2, "2726", 2, 0);
INSERT INTO dinghy (id, sail_number, dinghy_class_id, version) VALUES (3, "6745", 1, 0);
INSERT INTO dinghy (id, sail_number, dinghy_class_id, version) VALUES (4, "2928", 2, 0);
INSERT INTO dinghy (id, sail_number, dinghy_class_id, version) VALUES (5, "826", 3, 0);

INSERT INTO race (id, name, fleet_id, version) 
	VALUES (1, "Scorpion A", 1, 0);
INSERT INTO race (id, name, fleet_id, version) 
	VALUES (2, "Graduate A", 2, 0);
INSERT INTO race (id, name, fleet_id, version) 
	VALUES (3, "Comet A", 3, 0);
INSERT INTO race (id, name, fleet_id, version) 
	VALUES (4, "Handicap A", 4, 0);
INSERT INTO race (id, name, fleet_id, version) 
	VALUES (5, "Veterans A", 4, 0);
INSERT INTO race (id, name, fleet_id, version) 
	VALUES (6, "Ladies A", 4, 0);
	
INSERT INTO direct_race (id, duration, planned_laps, planned_start_time, `type`, start_type, chequered_flag_finish) 
	VALUES (1, 2700000000000, 5, "2026-4-24 14:10:00", "FLEET", "CSCCLUBSTART", 0);
INSERT INTO direct_race (id, duration, planned_laps, planned_start_time, `type`, start_type, chequered_flag_finish) 
	VALUES (2, 2700000000000, 4, "2026-4-24 14:30:00", "FLEET", "CSCCLUBSTART", 0);
INSERT INTO direct_race (id, duration, planned_laps, planned_start_time, `type`, start_type, chequered_flag_finish) 
	VALUES (3, 2700000000000, 4, "2026-4-24 14:30:00", "FLEET", "CSCCLUBSTART", 0);
INSERT INTO direct_race (id, duration, planned_laps, planned_start_time, `type`, start_type, chequered_flag_finish) 
	VALUES (4, 2700000000000, 4, "2026-4-24 14:10:00", "FLEET", "CSCCLUBSTART", 0);

INSERT INTO embedded_race (id) VALUES (5);
INSERT INTO embedded_race (id) VALUES (6);

INSERT INTO embedded_race_hosts (embedded_race_id, hosts_id) VALUES (5, 4);
INSERT INTO embedded_race_hosts (embedded_race_id, hosts_id) VALUES (6, 4);

INSERT INTO entry (id, helm_id, dinghy_id, crew_id, on_Last_lap, finished_race, early_finish, version) VALUES (1, 1, 1, 4, FALSE, FALSE, 0, 0);
INSERT INTO entry (id, helm_id, dinghy_id, crew_id, on_Last_lap, finished_race, early_finish, version) VALUES (2, 2, 3, 6, FALSE, FALSE, 0, 0);
INSERT INTO entry (id, helm_id, dinghy_id, crew_id, on_Last_lap, finished_race, early_finish, version) VALUES (3, 3, 4, null, FALSE, FALSE, 0, 0);
INSERT INTO entry (id, helm_id, dinghy_id, crew_id, on_Last_lap, finished_race, early_finish, version) VALUES (4, 3, 5, null, FALSE, FALSE, 0, 0);	
INSERT INTO entry (id, helm_id, dinghy_id, crew_id, on_Last_lap, finished_race, early_finish, version) VALUES (5, 1, 1, 4, FALSE, FALSE, 0, 0);
INSERT INTO entry (id, helm_id, dinghy_id, crew_id, on_Last_lap, finished_race, early_finish, version) VALUES (6, 3, 5, null, FALSE, FALSE, 0, 0);

INSERT INTO signed_up (id, race_id, entry_id, version) VALUES (1, 1, 1, 0);
INSERT INTO signed_up (id, race_id, entry_id, version) VALUES (2, 1, 2, 0);
INSERT INTO signed_up (id, race_id, entry_id, version) VALUES (4, 3, 4, 0);
INSERT INTO signed_up (id, race_id, entry_id, version) VALUES (3, 2, 3, 0);
INSERT INTO signed_up (id, race_id, entry_id, version) VALUES (5, 4, 5, 0);
INSERT INTO signed_up (id, race_id, entry_id, version) VALUES (6, 4, 6, 0);
INSERT INTO signed_up (id, race_id, entry_id, version) VALUES (7, 5, 5, 0);

UPDATE competitor_seq SET next_val = (SELECT MAX(id) + 50 FROM competitor);
UPDATE dinghy_seq SET next_val = (SELECT MAX(id) + 50 FROM dinghy);
UPDATE dinghy_class_seq SET next_val = (SELECT MAX(id) + 50 FROM dinghy_class);
UPDATE entry_seq SET next_val = (SELECT MAX(id) + 50 FROM entry);
UPDATE lap_seq SET next_val = 1;
UPDATE race_seq SET next_val = (SELECT MAX(id) + 50 FROM race);
UPDATE fleet_seq SET next_val = (SELECT MAX(id) + 50 FROM fleet);
UPDATE signed_up_seq SET next_val = (SELECT MAX(id) + 50 FROM signed_up);