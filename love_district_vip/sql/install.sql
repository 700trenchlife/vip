CREATE TABLE IF NOT EXISTS `love_district_vip_data` (
  `identifier` VARCHAR(60) NOT NULL,
  `home_x` FLOAT DEFAULT NULL,
  `home_y` FLOAT DEFAULT NULL,
  `home_z` FLOAT DEFAULT NULL,
  `last_daily` DATETIME DEFAULT NULL,
  `raffle_tickets` INT DEFAULT 0,
  PRIMARY KEY (`identifier`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `love_district_vip_leaderboard` (
  `identifier` VARCHAR(60) NOT NULL,
  `name` VARCHAR(100) DEFAULT NULL,
  `points` INT DEFAULT 0,
  PRIMARY KEY (`identifier`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
