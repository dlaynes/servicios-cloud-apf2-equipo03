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
) ENGINE=InnoDB AUTO_INCREMENT=8 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `applicant_documents`
--

LOCK TABLES `applicant_documents` WRITE;
/*!40000 ALTER TABLE `applicant_documents` DISABLE KEYS */;
INSERT INTO `applicant_documents` VALUES (1,'application/pdf','application/pdf','DNI',1,'2026-10-24 16:36:42.937268','DNI-prueba.pdf',NULL,NULL,NULL,'48205b79a56fec72f706c7866b0d6725024d0e1751eab812042c6b7a87b1961b',359,'PENDING','documents/4/6ef81e67-5444-4787-b0e7-11d51f56c675.pdf','prueba automatica de RF-03','2026-10-24 16:36:42.859643',4),(2,'application/pdf','application/pdf','DNI',0,NULL,'DNI-grande.pdf',NULL,NULL,NULL,'e16fa5d9b51928755db85b917f0297babaf22c7a47e97d9212adab56e61ba04e',8,'PENDING','documents/4/b5614e1f-9dfb-4886-8317-4ef2da0af25f.pdf',NULL,'2026-10-24 16:36:43.029742',4),(3,'application/pdf','application/pdf','DNI',1,'2026-10-24 16:40:28.861545','DNI-prueba.pdf','prueba automatica','2026-10-24 16:40:29.140680','admin','48205b79a56fec72f706c7866b0d6725024d0e1751eab812042c6b7a87b1961b',359,'APPROVED','documents/5/eec8d2f4-1073-4ab1-bcf8-087df2e949aa.pdf','prueba automatica de RF-03','2026-10-24 16:40:28.788962',5),(4,'application/pdf','application/pdf','DNI',0,NULL,'DNI-grande.pdf',NULL,NULL,NULL,'e16fa5d9b51928755db85b917f0297babaf22c7a47e97d9212adab56e61ba04e',8,'PENDING','documents/5/568d4520-ad41-4364-a38e-5a7d2b3d3011.pdf',NULL,'2026-10-24 16:40:28.929904',5),(5,'application/pdf','application/pdf','DNI',1,'2026-10-24 16:42:20.915617','DNI-prueba.pdf','prueba automatica','2026-10-24 16:42:21.242466','admin','48205b79a56fec72f706c7866b0d6725024d0e1751eab812042c6b7a87b1961b',359,'APPROVED','documents/6/9ce9b58a-5d69-4f9c-a065-9c66b6c77143.pdf','prueba automatica de RF-03','2026-10-24 16:42:20.801414',6),(6,'application/pdf','application/pdf','DNI',1,'2026-11-28 17:46:52.149482','DNI-prueba.pdf','prueba automatica','2026-11-28 17:46:52.534242','admin','48205b79a56fec72f706c7866b0d6725024d0e1751eab812042c6b7a87b1961b',359,'APPROVED','documents/7/d005ecff-5474-4c7e-b27b-f917da325979.pdf','prueba automatica de RF-03','2026-11-28 17:46:52.070613',7),(7,'application/pdf','application/pdf','DNI',1,'2026-11-28 18:24:07.532321','DNI-prueba.pdf','prueba automatica','2026-11-28 18:24:07.803985','admin','48205b79a56fec72f706c7866b0d6725024d0e1751eab812042c6b7a87b1961b',359,'APPROVED','documents/8/2103d74c-396e-4b0b-b912-49a5809451cf.pdf','prueba automatica de RF-03','2026-11-28 18:24:07.462507',8);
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
) ENGINE=InnoDB AUTO_INCREMENT=9 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `applicants`
--

LOCK TABLES `applicants` WRITE;
/*!40000 ALTER TABLE `applicants` DISABLE KEYS */;
INSERT INTO `applicants` VALUES (1,NULL,'BCP','Lima',NULL,_binary '\0','MINSA',NULL,'2026-II','REC-1792854809','PENDING',NULL,'2026-10-24 15:13:29.919965','RF1792854809','DNI','postulante1792854809@prueba.ejemplo',NULL,NULL,'Postulante de Prueba 1792854809','$2a$10$rBnTU.ZLmKw9pnha/KefUusZrfPnJN3bkdbd0OvZSooQ5eD4/UAjS',NULL,'2026-10-24 15:13:29.919977'),(2,NULL,'BCP','Lima',NULL,_binary '\0','MINSA',NULL,'2026-II','REC-1792855294','PENDING',NULL,'2026-10-24 15:21:34.335071','RF1792855294','DNI','postulante1792855294@prueba.ejemplo',NULL,NULL,'Postulante de Prueba 1792855294','$2a$10$M7TaKyUhewiuY0ISHHlZm.1A0mm0/r61bYOOQHZlzAzwi/D8f35Z6',NULL,'2026-10-24 15:21:34.335084'),(3,NULL,'BCP','Lima',NULL,_binary '\0','MINSA',NULL,'2026-II','REC-179285569122640','PENDING',NULL,'2026-10-24 15:28:11.321227','RF179285569122640','DNI','postulante179285569122640@prueba.ejemplo',NULL,NULL,'Postulante de Prueba 179285569122640','$2a$10$/TGDIIxcMxqBIXpTtSJJO.68ex6vncZ0BHwQxO3U71GHn50GqP3GS',NULL,'2026-10-24 15:28:11.321241'),(4,NULL,'BCP','Lima',NULL,_binary '\0','MINSA',NULL,'2026-II','REC-179285980224773','PENDING',NULL,'2026-10-24 16:36:42.382939','RF179285980224773','DNI','postulante179285980224773@prueba.ejemplo',NULL,NULL,'Postulante de Prueba 179285980224773','$2a$10$.M/sBeqeYRAM57.n2pXL0.IdtjX581GjRFlUb3nL6DH1lCrWTUiYS',NULL,'2026-10-24 16:36:42.382955'),(5,NULL,'BCP','Lima',NULL,_binary '\0','MINSA',NULL,'2026-II','REC-17928600284973','VALIDATED',NULL,'2026-10-24 16:40:28.613539','RF17928600284973','DNI','postulante17928600284973@prueba.ejemplo',NULL,NULL,'Postulante de Prueba 17928600284973','$2a$10$Ka4/WnAUdLtrqs3JU1p8leDA7TwHcv6FQmWAo8rldN.gRCrlrDJw2',NULL,'2026-10-24 16:40:29.105924'),(6,NULL,'BCP','Lima',NULL,_binary '\0','MINSA',NULL,'2026-II','REC-179286014031596','VALIDATED',NULL,'2026-10-24 16:42:20.485557','RF179286014031596','DNI','postulante179286014031596@prueba.ejemplo',NULL,NULL,'Postulante de Prueba 179286014031596','$2a$10$YNQEWl7KVJ2dmHMdq5TA6OPfesBcmMwrWSWBTu3XS0arNnej2RC7m',NULL,'2026-10-24 16:42:21.188909'),(7,NULL,'BCP','Lima',NULL,_binary '\0','MINSA',NULL,'2026-II','REC-17958880119108','VALIDATED',NULL,'2026-11-28 17:46:51.548602','RF17958880119108','DNI','postulante17958880119108@prueba.ejemplo',NULL,NULL,'Postulante de Prueba 17958880119108','$2a$10$N/VgB8H09gHQeGx0.RQ83OUtouJh/iT9rGSqdX24BqfVqCTrRhrwW',NULL,'2026-11-28 17:46:52.479388'),(8,NULL,'BCP','Lima',NULL,_binary '\0','MINSA',NULL,'2026-II','REC-17958902473155','VALIDATED',NULL,'2026-11-28 18:24:07.248253','RF17958902473155','DNI','postulante17958902473155@prueba.ejemplo',NULL,NULL,'Postulante de Prueba 17958902473155','$2a$10$TXhUwAO1Q0ZES4kpMicuP./s2D0MOZoPEEOfcubmYidP1gYV0Lir2',NULL,'2026-11-28 18:24:07.775844');
/*!40000 ALTER TABLE `applicants` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `backup_restore_test_20261128_205146`
--

DROP TABLE IF EXISTS `backup_restore_test_20261128_205146`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `backup_restore_test_20261128_205146` (
  `id` int NOT NULL AUTO_INCREMENT,
  `marker` varchar(64) NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `backup_restore_test_20261128_205146`
--

LOCK TABLES `backup_restore_test_20261128_205146` WRITE;
/*!40000 ALTER TABLE `backup_restore_test_20261128_205146` DISABLE KEYS */;
INSERT INTO `backup_restore_test_20261128_205146` VALUES (1,'before-restore');
/*!40000 ALTER TABLE `backup_restore_test_20261128_205146` ENABLE KEYS */;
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
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `comprobantes`
--

LOCK TABLES `comprobantes` WRITE;
/*!40000 ALTER TABLE `comprobantes` DISABLE KEYS */;
INSERT INTO `comprobantes` VALUES (1,'2026-10-24 16:40:29.273920','Lima','VALIDATED','2026-10-24 16:40:29.181304',NULL,'-','2026-II','0154546b-9a6b-4322-9671-8f1b03329c68','30afe3242c411c2af9221777475807a1501568036dd069f74de9c8e5897da505','ANNULLED','comprobantes/5/0154546b-9a6b-4322-9671-8f1b03329c68.pdf',5),(2,'2026-10-24 16:42:21.383100','Lima','VALIDATED','2026-10-24 16:42:21.286171',NULL,'-','2026-II','22f2a765-8dd8-406d-ae4e-cb9a2167afd0','7ea82900588dc6caae4514897e45b54295a61177614cadf5a94d089a8bc8936b','ANNULLED','comprobantes/6/22f2a765-8dd8-406d-ae4e-cb9a2167afd0.pdf',6),(3,'2026-11-28 17:46:52.709866','Lima','VALIDATED','2026-11-28 17:46:52.591406',NULL,'-','2026-II','532c665f-b474-483a-8a42-eeb43c130cd4','832cdb732d1ee835b4a25cc09d6b3a41cf6309985f1303aa6d3a01b6cc79f417','ANNULLED','comprobantes/7/532c665f-b474-483a-8a42-eeb43c130cd4.pdf',7),(4,'2026-11-28 18:24:07.920928','Lima','VALIDATED','2026-11-28 18:24:07.835764',NULL,'-','2026-II','5d65b973-d7ec-4f6d-92a6-f6dd7017ba1d','1aa22813434b977b2808ab3dc31cfe9da94b211829abb46766c7a7cae0ef2c7e','ANNULLED','comprobantes/8/5d65b973-d7ec-4f6d-92a6-f6dd7017ba1d.pdf',8);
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
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `exam_results`
--

LOCK TABLES `exam_results` WRITE;
/*!40000 ALTER TABLE `exam_results` DISABLE KEYS */;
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
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `users`
--

LOCK TABLES `users` WRITE;
/*!40000 ALTER TABLE `users` DISABLE KEYS */;
INSERT INTO `users` VALUES (1,'2026-10-24 15:27:29.566538','Administrador ASPEFO','$2a$10$tyJAn7U1TmgAf8/Yaxk1PefgdehsHHRSnNqFooO7dVVl.o1lpd86G','ADMIN','2026-10-24 15:27:29.566557','admin');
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

-- Dump completed on 2026-11-29  1:51:58
