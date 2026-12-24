CREATE DATABASE  IF NOT EXISTS `music4udb` /*!40100 DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci */ /*!80016 DEFAULT ENCRYPTION='N' */;
USE `music4udb`;
-- MySQL dump 10.13  Distrib 8.0.36, for Win64 (x86_64)
--
-- Host: localhost    Database: music4udb
-- ------------------------------------------------------
-- Server version	8.0.37

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!50503 SET NAMES utf8 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;

--
-- Table structure for table `songs`
--

DROP TABLE IF EXISTS `songs`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `songs` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `name` varchar(255) NOT NULL,
  `path` text NOT NULL,
  `album_id` bigint NOT NULL,
  `delete_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=89 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `songs`
--

LOCK TABLES `songs` WRITE;
/*!40000 ALTER TABLE `songs` DISABLE KEYS */;
INSERT INTO `songs` VALUES (11,'Red','Billie_Eilish_-_my_future__Official_Music_Video_(256k)_fdefe8c9-b914-4f4f-b091-4524baecab81.mp3',11,'2024-10-12 18:20:52'),(12,'Juno','Sabrina_Carpenter_-_Juno__Lyrics_(256k)_b9c9d69f-84c2-46a6-b46a-5fc690ad1322.mp3',12,'2024-10-12 18:20:52'),(13,'Bed_Chem','Sabrina_Carpenter_-_Bed_Chem__Lyrics_(256k)_cafc7163-539a-49b7-9323-d68c745bfc34.mp3',13,NULL),(14,'Coincidence','Sabrina_Carpenter_-_Coincidence__Lyrics_(256k)_d4458f8a-2f42-43a8-9ba5-a098e444b282.mp3',13,NULL),(15,'Don�t_Smile','Sabrina_Carpenter_-_Don�t_Smile__Lyrics_(256k)_7418cd33-a291-44fe-8e3d-1c9e5dbeaac4.mp3',13,NULL),(16,'Dumb Poetic','Sabrina_Carpenter_-_Dumb___Poetic__Lyrics_(256k)_73151485-3225-4720-9af7-dabe9c8b6de0.mp3',13,NULL),(17,'Espresso','Sabrina_Carpenter_-_Espresso__Lyrics_(256k)_393f8eaf-b39a-4fcc-9dac-f25cdaf13dc1.mp3',13,NULL),(18,'Good Graces','Sabrina_Carpenter_-_Good_Graces__Lyrics_(256k)_511e7096-2378-4cc4-aca9-64d502ef21aa.mp3',13,NULL),(19,'Juno','Sabrina_Carpenter_-_Juno__Lyrics_(256k)_96a26db3-7932-4162-82d9-15689617f6e0.mp3',13,NULL),(20,'Lie_To_Girls','Sabrina_Carpenter_-_Lie_To_Girls__Lyrics_(256k)_4a8fbd83-e74c-4ab6-a7e5-4317d78439b9.mp3',13,NULL),(21,'Please_Please_Please','Sabrina_Carpenter_-_Please_Please_Please__Lyric_Video_(256k)_7ea4ad26-281f-43ac-9a1b-470f8619695f.mp3',13,NULL),(22,'Sharpest_Tool','Sabrina_Carpenter_-_Sharpest_Tool__Lyrics_(256k)_8da4f498-1351-4f33-84bd-ad1f1e39d184.mp3',13,NULL),(23,'Slim_Pickins','Sabrina_Carpenter_-_Slim_Pickins__Lyrics_(256k)_17815bff-e1db-485d-9f7d-aa71585cf62d.mp3',13,NULL),(24,'Taste','Sabrina_Carpenter_-_Taste__Lyrics_(256k)_ee230fa7-b5d6-4ad0-8770-7d369cf9eeda.mp3',13,NULL),(25,'Birthday','Katy_Perry_-_Birthday(256k)_f7869063-091f-4bc2-8c1a-3851de74817c.mp3',14,NULL),(26,'By_The_Grace_Of_God','Katy_Perry_-_By_The_Grace_Of_God(256k)_7ca8d580-8ebe-4bbe-a42c-ed4c5a96a464.mp3',14,NULL),(27,'Choose_Your_Battles','Katy_Perry_-_Choose_Your_Battles(256k)_9fcba07e-addd-46e6-9fc0-950343dd985d.mp3',14,NULL),(28,'Dark Horse','Katy_Perry_-_Dark_Horse(256k)_d6310f83-e929-4640-91c8-2bde7924a885.mp3',14,NULL),(29,'Double Rainbow','Katy_Perry_-_Dark_Horse(256k)_94204248-e343-41c7-8819-dbe51063e745.mp3',14,NULL),(30,'Ghost','Katy_Perry_-_Ghost(256k)_8104e771-2820-46a7-90b0-ada4a0201d5e.mp3',14,NULL),(31,'International_Smile','Katy_Perry_-_International_Smile(256k)_1d5c79f4-8e9b-47c7-b9da-1b897a43b8aa.mp3',14,NULL),(32,'It_Takes_Two','Katy_Perry_-_It_Takes_Two(256k)_06815d9e-7e4a-4023-ac59-6660f35a22c8.mp3',14,NULL),(33,'Legendary_Lovers','Katy_Perry_-_Legendary_Lovers(256k)_e733c8f8-4084-4f3c-b26a-57c9293acd42.mp3',14,NULL),(34,'Love Me','Katy_Perry_-_Love_Me(256k)_dc4f50b9-74ec-487c-a176-c84f91ed5977.mp3',14,NULL),(35,'Roar','Katy_Perry_-_Roar(256k)_cf9b49fa-b603-4fbe-9976-b469c2529cf0.mp3',14,NULL),(36,'Spirtual','Katy_Perry_-_Spiritual(256k)_37ead008-8f82-4bce-b2fe-e172d00cf470.mp3',14,NULL),(37,'Unconditionally','Katy_Perry_-_Unconditionally(256k)_831f6a08-2097-4f55-8a71-cc4387235288.mp3',14,NULL),(38,'Walking_On_Air','Katy_Perry_-_Walking_On_Air(256k)_bc454dd6-3763-4f42-8d5f-edb6938fc261.mp3',14,NULL),(39,'1_step_forward,_3_steps_back','Olivia_Rodrigo_-_1_step_forward,_3_steps_back__Lyric_Video_(256k)_d20782d7-59d0-4d84-9ed1-5f06482badc2.mp3',15,NULL),(40,'brutal','Olivia_Rodrigo_-_brutal__Lyric_Video_(256k)_c5d63582-6564-4678-ba95-159365f9ad5d.mp3',15,NULL),(41,'deja_vu','Olivia_Rodrigo_-_deja_vu__Lyric_Video_(256k)_d655e5be-5644-47c4-8cf6-9a43870ed290.mp3',15,NULL),(42,'enough_for_you','Olivia_Rodrigo_-_enough_for_you__Lyric_Video_(256k)_a49cb3d4-9049-47e9-b268-90edf7f67f26.mp3',15,NULL),(43,'favorite_crime','Olivia_Rodrigo_-_favorite_crime__Lyric_Video_(256k)_7a7ebb09-76e8-4029-bac4-72c6b1ab95f6.mp3',15,NULL),(44,'good_4_u','Olivia_Rodrigo_-_good_4_u__Lyric_Video_(256k)_5c0c62d3-b7d3-4a6a-86d0-767b45452965.mp3',15,NULL),(45,'hope_ur_ok','Olivia_Rodrigo_-_good_4_u__Lyric_Video_(256k)_9fb90097-f416-475f-a047-3385b6a72cab.mp3',15,NULL),(46,'jealousy,_jealousy','Olivia_Rodrigo_-_jealousy,_jealousy__Lyric_Video_(256k)_b18a492a-2357-4b33-b8be-982209240ee1.mp3',15,NULL),(47,'traitor','Olivia_Rodrigo_-_traitor__Lyric_Video_(256k)_e9122cf1-bf5b-4160-b75a-cac19393d8fe.mp3',15,NULL),(48,'22','Taylor_Swift-_22(256k)_17a4ce0b-4472-43e3-96f8-d542470eeb99.mp3',16,NULL),(49,'All too well','Taylor_Swift-_All_Too_Well(256k)_453a60cc-7342-4488-97bd-db92b7d6c4f8.mp3',16,NULL),(50,'Begin Again','Taylor_Swift-_Begin_Again(256k)_69c9d011-9fea-4ba8-810b-ac0758dcce3d.mp3',16,NULL),(51,'Holy Ground','Taylor_Swift-_Begin_Again(256k)_e4713bdf-1172-45ba-95f5-9c3df32422c8.mp3',16,NULL),(52,'I_Knew_You_Were_Trouble','Taylor_Swift-_I_Knew_You_Were_Trouble(256k)_530f578a-e388-4121-bd63-3bc449520e87.mp3',16,NULL),(53,'Red','Taylor_Swift-_Red(256k)_79f7dcf8-e57c-42ec-ad37-5a475eb98dba.mp3',16,NULL),(54,'Sad Beautiful Tragic','Taylor_Swift-_Sad_Beautiful_Tragic(256k)_e6b85563-2ad4-4074-a35a-ea73e289a1f2.mp3',16,NULL),(55,'Starlight','Taylor_Swift-_Starlight(256k)_a80f4f70-cbd2-45bb-ad31-2aad89a45167.mp3',16,NULL),(56,'State of Grace','Taylor_Swift-_State_Of_Grace(128k)_cf97b211-a4aa-418e-9065-13d39504efbd.mp3',16,NULL),(57,'Stay Stay Stay','Taylor_Swift-_Stay_Stay_Stay(256k)_466d2051-46c0-4d2f-a679-28bb577a94b2.mp3',16,NULL),(58,'The Last Time','Taylor_Swift-_The_Last_Time__Featuring_Gary_Lightbody_of_Snow_Patrol_(256k)_50e9da83-0dac-47a4-8937-9bc7a2a46c5c.mp3',16,NULL),(59,'Treacherous','Taylor_Swift-_Treacherous(256k)_c9997baf-d97f-4a23-ab06-f5b37585c755.mp3',16,NULL),(60,'We_Are_Never_Ever_Getting_Back_Together','Taylor_Swift-_We_Are_Never_Ever_Getting_Back_Together(256k)_6072d2ed-bb7e-40eb-9240-ad777d246d16.mp3',16,NULL),(61,'Bad Blood','Taylor_Swift_-_Bad_Blood__Taylor_s_Version___Lyrics_(256k)_33497c95-7af8-4c6c-a4a2-fc1b992280d5.mp3',17,NULL),(62,'Blank Space','Taylor_Swift_-_Blank_Space__Taylor_s_Version___Lyrics_(256k)_d24841c9-1fa4-4464-b853-b759b3b7c064.mp3',17,NULL),(63,'Style','Taylor_Swift_-_Style__Taylor_s_Version___Lyrics_(256k)_154a344f-677c-4a43-aaf5-5c2c3cf1c7c4.mp3',17,NULL),(64,'All You Have To Do Was Stay','Taylor_Swift_All_You_Had_To_Do_Was_Stay_Taylor_s_Version_Lyric_V_aeec728a-6b9f-4e5f-a4cd-976bf1b5945f.mp3',17,NULL),(65,'How You Get The Girl','Taylor_Swift_How_You_Get_The_Girl_Taylor_s_Version_Lyric_Video_2_e3e44667-44c7-4843-831e-b618609fc1db.mp3',17,NULL),(66,'I Know Places','Taylor_Swift_I_Know_Places_Taylor_s_Version_Lyric_Video_256k_9b8b0360-4980-47db-a9fe-287fe6a63295.mp3',17,NULL),(67,'I Wish You Would','Taylor_Swift_I_Wish_You_Would_Taylor_s_Version_Lyrics_256k_953666b1-7acb-4225-adc4-bfe96a777bfe.mp3',17,NULL),(68,'Is It Over Now','Taylor_Swift_Is_It_Over_Now_Taylors_Version_From_The_Vault_Lyric_d3e43c52-88b0-40aa-b8e0-638e29d94360.mp3',17,NULL),(69,'New Romantics','Taylor_Swift_New_Romantics_Taylor_s_Version_Lyric_Video_256k_58fdc770-a20d-4adf-b995-9129eff62052.mp3',17,NULL),(70,'Out Of The Woods','Taylor_Swift_Out_Of_The_Woods_Taylor_s_Version_Lyrics_256k_18d62837-f8b5-4554-b2b7-790c679ef296.mp3',17,NULL),(71,'Shake It Off','Taylor_Swift_Shake_It_Off_Taylor_s_Version_Lyrics_256k_fe269b43-5c72-44ae-ae05-d6482868ee82.mp3',17,NULL),(72,'Welcome To New York','Taylor_Swift_Welcome_To_New_York_Taylor_s_Version_Lyrics_256k_8867e9ac-8b5d-4d79-a5dc-f7d429a8390a.mp3',17,NULL),(73,'Wonderland','Taylor_Swift_Welcome_To_New_York_Taylor_s_Version_Lyrics_256k_5a65e5ff-cdd7-4709-a4fe-baf314b53233.mp3',17,NULL),(74,'You Are In Love','Taylor_Swift_You_Are_In_Love_Taylor_s_Version_Lyrics_256k_e3c3860c-6652-49e9-b394-092eeba7cfab.mp3',17,NULL),(75,'A_Sweeter_Place','Selena_Gomez_-_A_Sweeter_Place__Official_Lyrics__ft._Kid_Cudi(256k)_b59e5bef-1e43-441f-bc5a-474978fdf2a1.mp3',18,NULL),(76,'Crowded_Room','Selena_Gomez_-_Crowded_Room__Official_Lyrics__ft._6LACK(256k)_3b4f6d88-8948-48c4-b329-26971929e497.mp3',18,NULL),(77,'Cut_You_Off','Selena_Gomez_-_Cut_You_Off__Official_Lyrics_(256k)_60e8a96c-5361-46fe-8ede-fb8a2af0ce09.mp3',18,NULL),(78,'Dance_Again','Selena_Gomez_-_Dance_Again__Official_Lyrics_(256k)_6735e9e9-f68d-4f4c-bef6-3bd74b88637d.mp3',18,NULL),(79,'Fun','Selena_Gomez_-_Fun__Official_Lyrics_(256k)_e859c513-1d27-43ef-9a7e-74382a1a1910.mp3',18,NULL),(80,'Kina Crazy','Selena_Gomez_-_Kinda_Crazy__Official_Lyrics_(256k)_a035b885-2e34-415f-8403-e7e015a03832.mp3',18,NULL),(81,'Let Me Get Me','Selena_Gomez_-_Let_Me_Get_Me__Official_Lyrics_(256k)_ab17af01-304f-4a67-a83f-03e6d772856e.mp3',18,NULL),(82,'Look At Her Now','Selena_Gomez_-_Look_At_Her_Now__Official_Lyrics_(256k)_51b392aa-75b4-429c-a2e5-f2e934bb33d2.mp3',18,NULL),(83,'Lose You To Love Me','Selena_Gomez_-_Lose_You_To_Love_Me__Official_Lyrics_(256k)_f01e12fd-7643-4e52-8ebb-771e7b4949f3.mp3',18,NULL),(84,'People You Know','Selena_Gomez_-_People_You_Know__Official_Lyrics_(256k)_e0a302ac-a6ce-4bde-bf0b-8ad78821411f.mp3',18,NULL),(85,'Rare','Selena_Gomez_-_Rare__Official_Lyrics_(256k)_633dbc90-3de8-4a9d-b978-7f258cc38c33.mp3',18,NULL),(86,'Ring','Selena_Gomez_-_Ring__Official_Lyrics_(256k)_59ff8aac-29e2-4c62-809c-e4b37f474c44.mp3',18,NULL),(87,'Vulnerable','Selena_Gomez_-_Vulnerable__Official_Lyrics_(256k)_01849aa6-d309-4c09-a290-29e48a8979d7.mp3',18,NULL),(88,'Birth of a Feather','Billie_Eilish_-_bad_guy__Lyrics_(256k)_1c936081-2ca6-4df0-a6d9-1ae1a96af244.mp3',19,NULL);
/*!40000 ALTER TABLE `songs` ENABLE KEYS */;
UNLOCK TABLES;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2024-10-15 23:09:17

CREATE TABLE IF NOT EXISTS `song_play_history` (
  `user_id` bigint NOT NULL,
  `song_id` bigint NOT NULL,
  `last_played_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `play_count` int unsigned NOT NULL DEFAULT 1,
  PRIMARY KEY (`user_id`, `song_id`),
  KEY `idx_song_play_history_recent` (`user_id`, `last_played_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `song_lyrics` (
  `song_id` bigint NOT NULL,
  `line_number` int NOT NULL,
  `start_time_ms` bigint NOT NULL,
  `lyric_text` text NOT NULL,
  PRIMARY KEY (`song_id`, `line_number`),
  KEY `idx_song_lyrics_timestamp` (`song_id`, `start_time_ms`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
