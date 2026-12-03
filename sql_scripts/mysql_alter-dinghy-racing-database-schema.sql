-- v2024.1.1 to v2024.2.2
USE dinghy_racing;

ALTER TABLE entry ADD COLUMN scoring_abbreviation CHAR(3) NULL;

-- v2024.2.2 to v2024.3.1
USE dinghy_racing;

ALTER TABLE race ADD COLUMN start_sequence_state VARCHAR(50) NULL;

-- v2024.5.1 to v2024.5.2
USE dinghy_racing;

CREATE TABLE competitor_seq (next_val BIGINT) engine=InnoDB;
INSERT INTO competitor_seq (next_val) SELECT MAX(id) + 50 FROM competitor;

CREATE TABLE dinghy_seq (next_val BIGINT) engine=InnoDB;
INSERT INTO dinghy_seq (next_val) SELECT MAX(id) + 50 FROM dinghy;

CREATE TABLE dinghy_class_seq (next_val BIGINT) engine=InnoDB;
INSERT INTO dinghy_class_seq (next_val) SELECT MAX(id) + 50 FROM dinghy_class;

CREATE TABLE entry_seq (next_val BIGINT) engine=InnoDB;
INSERT INTO entry_seq (next_val) SELECT MAX(id) + 50 FROM entry;

CREATE TABLE lap_seq (next_val BIGINT) engine=InnoDB;
INSERT INTO lap_seq (next_val) SELECT MAX(id) + 50 FROM lap;

CREATE TABLE race_seq (next_val BIGINT) engine=InnoDB;
INSERT INTO race_seq (next_val) SELECT MAX(id) + 50 FROM race;

DROP TABLE hibernate_sequence;

-- v2024.5.2 to v2024.5.3
USE dinghy_racing;

ALTER TABLE race DROP COLUMN actual_start_time;

-- v2024.5.3 to v2024.7.1
ALTER TABLE dinghy_class ADD COLUMN portsmouth_number SMALLINT;
ALTER TABLE race ADD COLUMN `type` VARCHAR(50) NOT NULL;
ALTER TABLE entry ADD COLUMN position SMALLINT NULL;

-- v2024.7.1 to v2024.8.1
ALTER TABLE race ADD COLUMN start_type VARCHAR(50) NOT NULL;

-- v2024.8.1 to v2024.12.2
ALTER TABLE entry ADD COLUMN corrected_time BIGINT;

-- v2024.12.2 to v2025.1.2
CREATE TABLE fleet (
	id BIGINT NOT NULL, 
	name VARCHAR(255) NOT NULL,
	version BIGINT, 
	CONSTRAINT PK_fleet_id PRIMARY KEY (id),
	CONSTRAINT UK_fleet_name UNIQUE (name)
) engine=InnoDB;

CREATE TABLE fleet_dinghy_classes (
	fleet_id BIGINT NOT NULL,
	dinghy_classes_id BIGINT NOT NULL,
	CONSTRAINT PK_fleet_dinghy_classes_fleet_id_dinghy_classes_id PRIMARY KEY (fleet_id, dinghy_classes_id),
	CONSTRAINT FK_fleet_fleet_id FOREIGN KEY (fleet_id) REFERENCES fleet (id),
	CONSTRAINT FK_dinghy_class_dinghy_classes_id FOREIGN KEY (dinghy_classes_id) REFERENCES dinghy_class (id),
	CONSTRAINT UK_fleet_dinghy_classes_fleet_id_dinghy_classes_id UNIQUE (fleet_id, dinghy_classes_id)
) engine=InnoDB;

CREATE TABLE fleet_seq (
	next_val BIGINT
) engine=InnoDB;
INSERT INTO fleet_seq VALUES ( 1 );

-- exisitng data needs race records to be mapped to fleet records so migration will be more complicated
--	0) Create required fleet records
-- 	0.1) Create Fleets
--	0.2) Map dinghy classes to fleets
--	1) Determine Race to fleet mappings for existing data
--	2) Generate script to map race records to fleet records
--	3) Drop race.dinghy_class_id table
--	4) add race.fleet_id column without NOT NULL constraint
--	5) update race.fleet_id with fleet ids
--	6) update race table to set NOT NULL constraint on fleet_id

ALTER TABLE race 
	DROP CONSTRAINT FK_race_dinghy_class_id,
	DROP COLUMN dinghy_class_id;

ALTER TABLE race 
	ADD COLUMN fleet_id BIGINT NOT NULL,
	DROP COLUMN start_sequence_state,
	ADD CONSTRAINT FK_race_fleet_id FOREIGN KEY (fleet_id) REFERENCES fleet (id);
	
ALTER TABLE dinghy_class
	ADD COLUMN external_name VARCHAR(255),
	MODIFY COLUMN portsmouth_number SMALLINT NOT NULL;
	
-- v2024.1.2 to 2025.4.3
ALTER TABLE race
	ADD COLUMN last_lead_entry_id BIGINT;
	
-- v2025.4.3 to 2025.7.2
ALTER TABLE race
	ADD COLUMN last_lead_entry_laps_completed INTEGER;
	
-- v2025.7.2 to 2025.7.3
ALTER TABLE entry
	ADD COLUMN on_last_lap BOOLEAN;
	
UPDATE entry SET on_last_lap = FALSE;

-- v2025.7.3 to v2025.8.2
ALTER TABLE entry
	ADD COLUMN finished_race BOOLEAN;
	
UPDATE entry SET finished_race = FALSE;

-- v2025.8.2 to v2025.9.2
CREATE TABLE direct_race (
	id BIGINT NOT NULL, 
	duration NUMERIC(21,0) NOT NULL, 
	planned_laps INTEGER NOT NULL, 
	planned_start_time TIMESTAMP(6) NOT NULL, 
	type ENUM ('FLEET','PURSUIT') NOT NULL, 
	start_type ENUM ('CSCCLUBSTART','RRS26') NOT NULL, 
	CONSTRAINT PK_direct_race_id PRIMARY KEY (id)
) engine=InnoDB;

CREATE TABLE signed_up_seq (
	next_val BIGINT
) engine=InnoDB;
INSERT INTO signed_up_seq VALUES ( 1 );

CREATE TABLE signed_up (
	id BIGINT NOT NULL,  
	race_id BIGINT, 
	entry_id BIGINT,
	position INTEGER, 
	version BIGINT, 
	CONSTRAINT PK_signed_up_id PRIMARY KEY (id)
) engine=InnoDB;

ALTER TABLE race ADD CONSTRAINT FK_race_last_lead_entry_id FOREIGN KEY (last_lead_entry_id) REFERENCES entry (id);
ALTER TABLE direct_race ADD CONSTRAINT FK_direct_race_race_id FOREIGN KEY (id) REFERENCES race (id);
ALTER TABLE signed_up ADD CONSTRAINT FK_signed_up_race_id FOREIGN KEY (race_id) REFERENCES race (id);
ALTER TABLE signed_up ADD CONSTRAINT FK_signed_up_entry_id FOREIGN KEY (entry_id) REFERENCES entry (id);

INSERT INTO direct_race (id, duration, planned_laps, planned_start_time, `type`, start_type) SELECT id, duration, planned_laps, planned_start_time, `type`, start_type from race;

INSERT INTO signed_up (id, race_id, entry_id, position, version) SELECT id, race_id, id, position, 0 FROM entry; 

UPDATE signed_up_seq SET next_val = (SELECT MAX(id) + 50 FROM signed_up);

ALTER TABLE race
	DROP COLUMN duration,
	DROP COLUMN planned_laps,
	DROP COLUMN planned_start_time,
	DROP COLUMN start_type,
	DROP COLUMN type,
	DROP CONSTRAINT UK_race_name_planned_start_time;

ALTER TABLE entry
	DROP CONSTRAINT FK_entry_race_id,
	DROP CONSTRAINT FK_entry_dinghy_id,
	DROP CONSTRAINT FK_entry_crew_id,
	DROP CONSTRAINT FK_entry_helm_id,
	DROP CONSTRAINT UK_entry_helm_id_dinghy_id_race_id,
    DROP CONSTRAINT UK_entry_helm_id_race_id,
    DROP CONSTRAINT UK_entry_dinghy_id_race_id,
    DROP CONSTRAINT UK_entry_crew_id_race_id,
	DROP COLUMN race_id,
	DROP COLUMN position;

ALTER TABLE entry 
	ADD CONSTRAINT FK_entry_helm_id FOREIGN KEY (helm_id) REFERENCES competitor (id),
	ADD CONSTRAINT FK_entry_crew_id FOREIGN KEY (crew_id) REFERENCES competitor (id),
	ADD CONSTRAINT FK_entry_dinghy_id FOREIGN KEY (dinghy_id) REFERENCES dinghy (id);
    
-- v2025.9.2 to v2026.5.1
CREATE TABLE embedded_race (
	id BIGINT NOT NULL,
    CONSTRAINT PK_embedded_race_id PRIMARY KEY (id)
) engine=InnoDB;

CREATE TABLE embedded_race_hosts (
	embedded_race_id BIGINT NOT NULL,
    hosts_id BIGINT NOT NULL,
    CONSTRAINT PK_embedded_race_hosts_embedded_race_id_hosts_id PRIMARY KEY (embedded_race_id, hosts_id)
) engine=InnoDB;

-- !!! Previous ALTER TABLE scripts has created incorrectlt named FK constraints
-- if databse was created using create database script these FK constarints should be correctly named
ALTER TABLE fleet_dinghy_classes DROP CONSTRAINT FK_fleet_fleet_id;
ALTER TABLE fleet_dinghy_classes DROP CONSTRAINT FK_dinghy_class_dinghy_classes_id;
ALTER TABLE fleet_dinghy_classes ADD CONSTRAINT FK_fleet_dinghy_classes_fleet_id FOREIGN KEY (fleet_id) REFERENCES fleet (id);
ALTER TABLE fleet_dinghy_classes ADD CONSTRAINT FK_fleet_dinghy_classes_dinghy_classes_id FOREIGN KEY (dinghy_classes_id) REFERENCES dinghy_class (id);

ALTER TABLE embedded_race_hosts ADD CONSTRAINT FK_embedded_race_hosts_hosts_id FOREIGN KEY (hosts_id) REFERENCES direct_race (id);

-- if data exits in entry table it will need to be copied to signed_up before it is deleted from entry
ALTER TABLE signed_up ADD COLUMN corrected_time NUMERIC(21,0);

ALTER TABLE entry DROP COLUMN corrected_time;

-- (!!! create script for version v2025.9.1 sets unique on race.last_lead_entry. Do not want this set.)
	-- ALTER TABLE race
	-- 	DROP CONSTRAINT FK_race_last_lead_entry_id,
	-- 	DROP CONSTRAINT last_lead_entry_id;
    
	-- ALTER TABLE race
	-- 	ADD CONSTRAINT FK_race_last_lead_entry_id FOREIGN KEY (last_lead_entry_id) REFERENCES entry (id);    

-- v2026.5.1 to v2026.5.2
ALTER TABLE direct_race ADD COLUMN start_time_offset NUMERIC(21,0) DEFAULT 0;
UPDATE race set version = version + 1;

-- v2026.5.2 to v2026.12.1
CREATE TABLE dropbox_token_seq (
	next_val BIGINT NOT NULL,
  PRIMARY KEY (next_val)
) engine=InnoDB;
INSERT INTO dropbox_token_seq VALUES ( 50 );

CREATE TABLE dropbox_token (
  id BIGINT NOT NULL,
  access_token VARCHAR(2048) DEFAULT NULL,
  refresh_token VARCHAR(255) DEFAULT NULL,
  expires_at BIGINT DEFAULT NULL,
  PRIMARY KEY (id)
) ENGINE=InnoDB;

ALTER TABLE direct_race ADD COLUMN chequered_flag_finish TINYINT NOT NULL;

ALTER TABLE entry ADD COLUMN early_finish TINYINT NOT NULL;

