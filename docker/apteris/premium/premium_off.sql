-- Desfaz premium_on.sql (contas criadas depois dele ficam sem dias de premium).
DROP TRIGGER IF EXISTS `apteris_premium_insert`;
DROP TRIGGER IF EXISTS `apteris_premium_update`;
UPDATE `accounts` SET `premdays` = 0, `premdays_purchased` = 0, `lastday` = 0
	WHERE `id` NOT IN (SELECT `id` FROM `apteris_premium_backup`);
UPDATE `accounts` a JOIN `apteris_premium_backup` b ON b.`id` = a.`id`
	SET a.`premdays` = b.`premdays`, a.`premdays_purchased` = b.`premdays_purchased`, a.`lastday` = b.`lastday`;
DROP TABLE `apteris_premium_backup`;
