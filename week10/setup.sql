-- Week 10: Signup funnel by campaign (strict step order)
DROP TABLE IF EXISTS events, users, campaigns, funnel_steps CASCADE;

CREATE TABLE campaigns (
  campaign_id   INT PRIMARY KEY,
  campaign_name TEXT NOT NULL
);
INSERT INTO campaigns VALUES
(1,'Google Search'),(2,'Facebook Ads'),(3,'TikTok'),(4,'Email Newsletter');

CREATE TABLE funnel_steps (
  step_no    INT PRIMARY KEY,
  event_name TEXT NOT NULL
);
INSERT INTO funnel_steps VALUES
(1,'visit'),(2,'signup'),(3,'trial_start'),(4,'paid');

CREATE TABLE users (
  user_id     INT PRIMARY KEY,
  campaign_id INT REFERENCES campaigns(campaign_id),
  is_internal BOOLEAN NOT NULL
);
INSERT INTO users VALUES
(101,1,false),(102,1,false),(103,1,false),(104,1,false),(105,1,true),
(201,2,false),(202,2,false),(203,2,false),(204,2,false),
(301,3,false),(302,3,false),(303,3,false);

CREATE TABLE events (
  event_id   INT PRIMARY KEY,
  user_id    INT REFERENCES users(user_id),
  event_name TEXT NOT NULL,
  event_ts   TIMESTAMP NOT NULL
);
INSERT INTO events VALUES
(1 ,101,'visit'      ,'2026-11-02 09:00'),
(2 ,101,'visit'      ,'2026-11-02 09:00'),
(3 ,101,'signup'     ,'2026-11-02 09:10'),
(4 ,101,'trial_start','2026-11-03 10:00'),
(5 ,101,'paid'       ,'2026-11-10 12:00'),
(6 ,102,'visit'      ,'2026-11-03 14:00'),
(7 ,102,'signup'     ,'2026-11-03 14:20'),
(8 ,102,'trial_start','2026-11-04 09:00'),
(9 ,103,'visit'      ,'2026-11-04 11:00'),
(10,104,'visit'      ,'2026-11-05 16:00'),
(11,104,'signup'     ,'2026-11-05 16:05'),
(12,104,'paid'       ,'2026-11-06 10:00'),
(13,105,'visit'      ,'2026-11-01 08:00'),
(14,105,'signup'     ,'2026-11-01 08:01'),
(15,105,'trial_start','2026-11-01 08:02'),
(16,105,'paid'       ,'2026-11-01 08:03'),
(17,201,'visit'      ,'2026-11-02 10:00'),
(18,201,'signup'     ,'2026-11-02 10:15'),
(19,201,'trial_start','2026-11-02 10:30'),
(20,201,'paid'       ,'2026-11-09 09:00'),
(21,201,'paid'       ,'2026-11-09 09:00'),
(22,202,'visit'      ,'2026-11-03 19:00'),
(23,202,'signup'     ,'2026-11-03 19:10'),
(24,202,'signup'     ,'2026-11-03 19:10'),
(25,202,'trial_start','2026-11-05 08:00'),
(26,202,'paid'       ,'2026-11-12 08:00'),
(27,203,'visit'      ,'2026-11-06 12:00'),
(28,204,'signup'     ,'2026-11-07 09:00'),
(29,204,'visit'      ,'2026-11-07 09:30'),
(30,204,'trial_start','2026-11-08 10:00'),
(31,301,'visit'      ,'2026-11-04 08:00'),
(32,301,'trial_start','2026-11-04 08:20'),
(33,301,'signup'     ,'2026-11-04 08:30'),
(34,301,'paid'       ,'2026-11-11 08:00'),
(35,302,'visit'      ,'2026-11-05 21:00'),
(36,302,'visit'      ,'2026-11-05 21:00');
