-- MySQL dump 10.13  Distrib 8.0.46, for Linux (x86_64)
--
-- Host: localhost    Database: enao
-- ------------------------------------------------------
-- Server version	8.0.46

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!50503 SET NAMES utf8mb4 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;

--
-- Current Database: `enao`
--

CREATE DATABASE /*!32312 IF NOT EXISTS*/ `enao` /*!40100 DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci */ /*!80016 DEFAULT ENCRYPTION='N' */;

USE `enao`;

--
-- Table structure for table `applicant_documents`
--

DROP TABLE IF EXISTS `applicant_documents`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `applicant_documents` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `declared_content_type` varchar(100) NOT NULL,
  `detected_content_type` varchar(100) NOT NULL,
  `document_type` varchar(50) NOT NULL,
  `download_count` bigint NOT NULL,
  `last_download_at` datetime(6) DEFAULT NULL,
  `original_name` varchar(255) NOT NULL,
  `review_comment` varchar(500) DEFAULT NULL,
  `reviewed_at` datetime(6) DEFAULT NULL,
  `reviewed_by` varchar(100) DEFAULT NULL,
  `sha256` varchar(64) NOT NULL,
  `size_bytes` bigint NOT NULL,
  `status` enum('APPROVED','PENDING','REJECTED') NOT NULL,
  `storage_key` varchar(255) NOT NULL,
  `upload_comment` varchar(500) DEFAULT NULL,
  `uploaded_at` datetime(6) NOT NULL,
  `applicant_id` bigint NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_document_storage_key` (`storage_key`),
  KEY `ix_documents_applicant` (`applicant_id`),
  KEY `ix_documents_type_status` (`document_type`,`status`),
  CONSTRAINT `FKalk36pkidjiti0lid91xbfk12` FOREIGN KEY (`applicant_id`) REFERENCES `applicants` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `applicant_documents`
--

LOCK TABLES `applicant_documents` WRITE;
/*!40000 ALTER TABLE `applicant_documents` DISABLE KEYS */;
/*!40000 ALTER TABLE `applicant_documents` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `applicants`
--

DROP TABLE IF EXISTS `applicants`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `applicants` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `address` varchar(255) DEFAULT NULL,
  `bank` varchar(255) DEFAULT NULL,
  `campus` varchar(255) DEFAULT NULL,
  `country` varchar(255) DEFAULT NULL,
  `international_university` bit(1) DEFAULT NULL,
  `organization` enum('ESSALUD','GOB_LOCAL','MINSA','MIN_INTERIOR') DEFAULT NULL,
  `other_university` varchar(255) DEFAULT NULL,
  `period` varchar(255) DEFAULT NULL,
  `receipt_code` varchar(255) DEFAULT NULL,
  `status` enum('PENDING','REJECTED','VALIDATED') DEFAULT NULL,
  `university` varchar(255) DEFAULT NULL,
  `created_at` datetime(6) NOT NULL,
  `doc_number` varchar(255) NOT NULL,
  `doc_type` varchar(255) NOT NULL,
  `email` varchar(255) NOT NULL,
  `emergency_contact` varchar(255) DEFAULT NULL,
  `emergency_phone` varchar(255) DEFAULT NULL,
  `full_name` varchar(255) NOT NULL,
  `password_hash` varchar(255) NOT NULL,
  `phone` varchar(255) DEFAULT NULL,
  `updated_at` datetime(6) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_applicant_doc` (`doc_number`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `applicants`
--

LOCK TABLES `applicants` WRITE;
/*!40000 ALTER TABLE `applicants` DISABLE KEYS */;
INSERT INTO `applicants` VALUES (1,'Av. Universitaria 123, Lima','Banco de la Nacion',NULL,NULL,_binary '\0','MINSA',NULL,NULL,'OP-98234123','VALIDATED','UNMSM - Universidad Nacional Mayor de San Marcos','2026-12-02 03:20:46.302513','72345678','DNI','j.mendoza@unmsm.edu.pe','Maria Salar','912345678','JEAN PIERRE MENDOZA SALAR','$2a$10$Og3Vs62FMYFTG6qFlr/GHOhmIaTbSCtlk3BgvLH8/ZwoeSCqY7uE2','987654321','2026-12-02 03:20:46.302535');
/*!40000 ALTER TABLE `applicants` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `backup_restore_20261203_155525`
--

DROP TABLE IF EXISTS `backup_restore_20261203_155525`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `backup_restore_20261203_155525` (
  `id` int NOT NULL AUTO_INCREMENT,
  `marker` varchar(64) NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `backup_restore_20261203_155525`
--

LOCK TABLES `backup_restore_20261203_155525` WRITE;
/*!40000 ALTER TABLE `backup_restore_20261203_155525` DISABLE KEYS */;
INSERT INTO `backup_restore_20261203_155525` VALUES (1,'before-restore');
/*!40000 ALTER TABLE `backup_restore_20261203_155525` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `comprobantes`
--

DROP TABLE IF EXISTS `comprobantes`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `comprobantes` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `annulled_at` datetime(6) DEFAULT NULL,
  `campus` varchar(100) NOT NULL,
  `enrollment_status` varchar(30) NOT NULL,
  `generated_at` datetime(6) NOT NULL,
  `generated_by` varchar(100) DEFAULT NULL,
  `institution` varchar(255) NOT NULL,
  `period` varchar(50) NOT NULL,
  `serial` varchar(36) NOT NULL,
  `sha256` varchar(64) NOT NULL,
  `state` enum('ACTIVE','ANNULLED') NOT NULL,
  `storage_key` varchar(255) NOT NULL,
  `applicant_id` bigint NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_comprobante_serial` (`serial`),
  KEY `ix_comprobantes_applicant` (`applicant_id`),
  KEY `ix_comprobantes_state` (`state`),
  CONSTRAINT `FKsi5bxwqc3k3g4hl2we0n6yj3j` FOREIGN KEY (`applicant_id`) REFERENCES `applicants` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `comprobantes`
--

LOCK TABLES `comprobantes` WRITE;
/*!40000 ALTER TABLE `comprobantes` DISABLE KEYS */;
/*!40000 ALTER TABLE `comprobantes` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `exam_results`
--

DROP TABLE IF EXISTS `exam_results`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `exam_results` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `maximum_score` double DEFAULT NULL,
  `published_at` datetime(6) DEFAULT NULL,
  `score` double DEFAULT NULL,
  `status` enum('ANNULLED','NOT_AVAILABLE','PUBLISHED') DEFAULT NULL,
  `applicant_id` bigint NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `UK9gcsp03ml3747xdhj34jqwokv` (`applicant_id`),
  CONSTRAINT `FKhbuoqq2wm0lm5mk20yxh7aquo` FOREIGN KEY (`applicant_id`) REFERENCES `applicants` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `exam_results`
--

LOCK TABLES `exam_results` WRITE;
/*!40000 ALTER TABLE `exam_results` DISABLE KEYS */;
INSERT INTO `exam_results` VALUES (1,100,'2026-12-02 03:20:46.326497',85.5,'PUBLISHED',1);
/*!40000 ALTER TABLE `exam_results` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `users`
--

DROP TABLE IF EXISTS `users`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `users` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `created_at` datetime(6) NOT NULL,
  `full_name` varchar(255) NOT NULL,
  `password_hash` varchar(255) NOT NULL,
  `role` enum('ADMIN','APPLICANT','MAINTAINER') NOT NULL,
  `updated_at` datetime(6) NOT NULL,
  `username` varchar(255) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_user_username` (`username`)
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `users`
--

LOCK TABLES `users` WRITE;
/*!40000 ALTER TABLE `users` DISABLE KEYS */;
INSERT INTO `users` VALUES (1,'2026-12-02 03:20:45.675061','Administrador ASPEFO','$2a$10$F..gPY.fDzQ8Cva/oiE7tuZC2GVI5XR2dqBLzj7wP0iimm.ouzEk2','ADMIN','2026-12-02 03:20:45.675083','admin'),(2,'2026-12-02 03:20:46.118984','Mantenedor ENAO','$2a$10$T0W5qRV3Yzo2ffuwwBrhKex0Dyq/XoWLPixXFtlXj9WHRy96AIOyK','MAINTAINER','2026-12-02 03:20:46.119056','maintainer');
/*!40000 ALTER TABLE `users` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Dumping routines for database 'enao'
--
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2026-12-03 20:56:05
