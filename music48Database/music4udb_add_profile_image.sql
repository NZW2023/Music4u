ALTER TABLE `users`
ADD COLUMN IF NOT EXISTS `profile_image` varchar(255) DEFAULT NULL;
