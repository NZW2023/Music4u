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
-- Table structure for table `artists`
--

DROP TABLE IF EXISTS `artists`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `artists` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `name` varchar(255) NOT NULL,
  `image` text NOT NULL,
  `delete_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=18 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `artists`
--

LOCK TABLES `artists` WRITE;
/*!40000 ALTER TABLE `artists` DISABLE KEYS */;
INSERT INTO `artists` VALUES (7,'Taylor Swift','19a0e3a6-cedd-4fa1-add8-3e9cc4c7a1e7_f9c35915-6cc9-4633-a8b7-f7d53980dd9d.jpg','2024-10-12 16:47:24'),(8,'Sabrina Carpenter','sabrina carpenter3_98ffd633-647d-46d3-bcfa-88417b5b4f2f.jpg',NULL),(9,'Katy Perry','Katy_Perry_-_Prism_cover_2a8db05e-ef83-4bd6-838f-a34c25a6b242.png','2024-10-12 00:15:33'),(10,'Katy Perry','katy_perry_fireworks_4a7dbe29-5541-463a-942d-8399797fdfb8.jpg','2024-10-12 00:23:54'),(11,'Katy Perry','KP_75c2d104-919b-49ec-b211-506ae477b336.jpg',NULL),(12,'Katy Perry','KP_aa1dc04b-0f66-432a-8ab1-f14ad2548e33.jpg','2024-10-12 17:01:37'),(13,'Olivia Rodrigo','OR2_4760cb8a-f127-46b4-94a7-d02bc99a7810.jpg',NULL),(14,'Taylor Swift','TS1_1789a0c0-7776-4024-8c65-d8f15bca441e.jpg','2024-10-12 18:20:52'),(15,'Taylor Swift','TS_77bb8a39-a3f0-4d75-8ba1-7db097540c8f.png',NULL),(16,'Selena Gomez','Selena-Gomez-via-Instagram_5e7d5e7e-1af4-47ed-8f6f-fc403965fe07.jpg',NULL),(17,'Billie Eillish','kp3_2ce738aa-bcb8-4c4a-a536-293f810d9fae.jpg',NULL);
/*!40000 ALTER TABLE `artists` ENABLE KEYS */;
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
