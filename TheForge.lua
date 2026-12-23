--[[
  The Forge | Mine Rock + Sell Ore + Auto Parry/Boss/Comet/Potion/Forge   (v0.7.29)
  ขุดหิน + ขายแร่ / mine rocks + sell ore

  >>> แก้อะไรไปในเวอร์ชันนี้ (v0.7.24 -> v0.7.25) - 2026-12-23 <<<
  1) Auto Boss: ตีบอสใช้หลักเดียวกับตีมอนและขุดหิน ยึดจุด hitbox ของบอส (part ชื่อ Hitbox ถ้ามี ถ้าไม่มีใช้จุดตัวบอสเดิม) แล้วใช้ค่าด้านที่ตี + offset X/Y/Z ชุดเดียวกับมอน/หิน
  2) ขุดเสาโล่ของบอสก็ใช้หลักเดียวกัน (จุดยืน/หันหน้า/ระยะจาก offset)
  3) combatAttack เพิ่มตัวเลือก toolArg และ skills ให้ใช้ตีด้วยพิกแอกซ์ได้โดยไม่ต้องเขียนลูปตีซ้ำ; ข้อความอธิบาย offset เพิ่มคำว่าบอส

  >>> เวอร์ชันก่อนหน้า (v0.7.23 -> v0.7.24) - 2026-12-23 <<<
  1) Auto Boss: แก้โหมด Waypoint ให้บินต่อจากจุดวาร์ปไปจุดสร้างห้องด้วย เพราะจุด waypoint อยู่ห่างจากประตูจริง (ประมาณ 110-620 ระยะในเกม) วาร์ปอย่างเดียวจึงสร้างห้องไม่ได้
  2) Waypoint = วาร์ปไปจุดใกล้บอสก่อน แล้วบินต่อช่วงสั้นๆ ไปหน้าประตูสร้างห้อง / Tween = บินตรงไปหน้าประตูอย่างเดียวเหมือนเดิม
  3) ข้อความอธิบายใน UI เปลี่ยนให้ตรงกับการทำงานจริง

  >>> เวอร์ชันก่อนหน้า (v0.7.22 -> v0.7.23) - 2026-12-23 <<<
  1) Auto Boss: เพิ่มช่องเลือกวิธีไปหาบอสใน Misc > Auto Boss มี 2 แบบให้เลือก: Waypoint (วาร์ปไปจุดใกล้บอสอย่างเดียว ไม่บินต่อ) หรือ Tween (บินไปจุดสร้างห้องอย่างเดียว ไม่วาร์ป)
  2) ใช้วิธีที่เลือกแบบเดียวตลอด ไม่ผสมสองแบบเหมือนเดิม; config เก่าที่ยังไม่มีค่านี้จะใช้ Waypoint เป็นค่าเริ่มต้น
  3) ถ้าเลือก Waypoint จะรอให้ตัวละครถูกวาร์ปจริง (สูงสุด 3 วิ) ก่อนสร้างห้อง กันสร้างห้องก่อนตัววาร์ปเสร็จ

  >>> เวอร์ชันก่อนหน้า (v0.7.21 -> v0.7.22) - 2026-12-23 <<<
  1) Auto Boss ทำได้หลายบอสในรอบเดียว: ช่องเลือกบอสเปลี่ยนเป็นเลือกได้หลายตัว (Misc > Auto Boss) ระบบวนตามลำดับ Skeleton King -> Golem -> Asura's Incarnate และย้ายเกาะ 2 -> 3 -> 4 ให้เอง
  2) cooldown ของบอสแยกตามตัว: ติด cooldown ตัวไหนก็ข้ามไปทำตัวที่พร้อมก่อน ตัวที่ติดจะกลับมาทำเองเมื่อครบเวลา และการพักหลังล้มหลายครั้งก็แยกตามบอสเหมือนกัน
  3) ค่า Tier แยกช่องต่อบอส (Skeleton King / Golem / Asura's Incarnate) จำค่าของแต่ละตัวแยกกัน
  4) config เก่า (บอสตัวเดียว + cooldown ตัวเดียว) แปลงเป็นแบบใหม่ให้อัตโนมัติ ไม่ต้องตั้งใหม่
  5) ยังไม่เพิ่ม RaidService.Retry กับ ProximityService.Functionals/ForceDialogue เพราะรอ Garnt ส่ง trace args (ค่าที่เกมส่งไป) จากในเกมมาก่อน

  >>> เวอร์ชันก่อนหน้า (v0.7.20 -> v0.7.21) - 2026-12-23 <<<
  1) Misc > Extras: เพิ่มปุ่ม "สแกน Remote ในแผนที่นี้" ดูรายชื่อ remote (ช่องที่สคริปต์ใช้ส่งคำสั่งหาเกม) ทั้งหมดที่มองเห็นในแผนที่นี้ แค่ดูอย่างเดียว ไม่ส่งคำสั่งให้เกม และมีปุ่มคัดลอกผลไว้ส่งต่อ
  2) Misc > Teleport: เพิ่มปุ่มวาร์ป Waypoint ครบทุกจุดที่เจอในไฟล์แผนที่ (Village, RuinedCave, Goblin King, Ferry, Spider Cave, The Peak, Holy Tree, Bamboo Cave, Shogun's Island, Raids) ใช้ remote RequestTeleport ตัวเดิม
  3) ตอนเปิดสคริปต์จะตรวจของสำคัญในแผนที่ให้อัตโนมัติ (remote หลัก จุดวาร์ป จุดสร้างห้องบอส Raid/Abyss) ถ้าขาดจะบอกใน Misc > Extras ว่าอะไรหายและกระทบฟีเจอร์ไหน แค่ดู ไม่ปิดหรือแก้ค่าอะไรเอง
  4) ตรวจโค้ด Raid/Abyss กับไฟล์แผนที่รอบใหม่แล้ว ชื่อ path และ remote ตรงกันทุกจุด (The Abyss มี RaidLevels ชั้น 1-2, แมพ Raid ทั้ง 4 ใช้ PlaceId เดียวกัน) ชื่อห้องที่ส่งเข้า Search ยังเป็นแบบที่ต้องรอ Garnt ยืนยันเหมือนเดิม

  >>> เวอร์ชันก่อนหน้า (v0.7.19 -> v0.7.20) - 2026-12-22 <<<
  1) Auto Boss รองรับ 3 บอส: Skeleton King (เกาะ 2), Golem (เกาะ 3), Asura's Incarnate (เกาะ 4) ใช้ waypoint และจุดสร้างห้องตามไฟล์บันทึกของเกม
  2) Auto Boss ย้ายเกาะเองเมื่อตัวละครยังไม่ใช่เกาะของบอส และสั่งให้สคริปต์รันต่อหลังย้ายเกาะผ่าน queue_on_teleport (ต้องใส่ลิงก์สคริปต์ในช่องลิงก์ก่อน)
  3) เพิ่มปุ่มย้ายเกาะ 1-4 ใน Misc > Teleport ทุกปุ่มจะวางประตูวาร์ป (PortalTool) ก่อนแล้วค่อยสั่งย้ายเกาะ พร้อมช่องใส่ลิงก์สคริปต์สำหรับรันต่อ
  4) ข้อความสถานะของ Auto Boss ใช้ระบบภาษา TH/EN ครบ และเก็บค่า Tier แยกตามบอส (config เก่าโหลดได้เหมือนเดิม)

  >>> เวอร์ชันก่อนหน้า (v0.7.18 -> v0.7.19) - 2026-12-22 <<<
  1) Auto Forge: ปิดสวิตช์ Auto Forge แล้วลูปคลิก Mold หยุดตาม (เดิมเช็คแค่ doMold) และ active() เช็คผ่าน farmRunning() เหมือน addon อื่น
  2) Auto Forge: ตอน stop ยกเลิก hook ของ Melt/Pour แล้วคืนฟังก์ชันเดิมให้เกม (เดิม hook ค้าง); RenderStepped จำผล endScreen/HammerMinigame สั้นๆ แทนการไล่ทั้ง GUI ทุกเฟรม
  3) Auto Potion: parseDuration อ่าน "1.5" เป็น 1.5 ไม่แยกเป็น 1 กับ 5 (เดิม 1.5 กลายเป็น 65 วิ); countPotionInBag ไม่ให้ MinerPotion I ไปนับรวม MinerPotion II
  4) Auto Boss: cometActive จำผลสั้นๆ กัน flyTo ไล่หา comet ทุกเฟรม, Asura ที่ถูก comet ตัดกลางคันเลิกรอบเงียบๆ ไม่นับรอบล้ม, looksGone อ่านค่า Health/HP ทีละช่องและรับเฉพาะตัวเลข
  5) Auto Comet/Presents: เช็ค Part ยังอยู่ก่อนอ่านตำแหน่ง (กัน error ตอนของหาย), looksGone อ่านเฉพาะค่า Health/HP ที่เป็นตัวเลข, รายงานสถานะกัน error ด้วย pcall
  6) Raid: ผูก event ต่อใหม่ได้หลัง teleport (remote ตัวใหม่), clear รายการ hook ตอน stop, findTarget ใช้ขอบเขต ±30 เดียวกับ arenaAt
  7) Dungeon/Multi/Race: attemptEnter หยุดทันทีเมื่อปิดสวิตช์กลางทาง, AutoMulti เลิกเขียนค่า config ที่ไม่มีจริง, race/dungeon ไม่โหลดสถานะเปิดค้างจากรอบก่อน (แบบเดียวกับ raid)
  8) Frostbound: ข้อความ "big door" ต้องเป็น "go through the big door(s)" เท่านั้น (กันจบ stage 2 ไว), sleighMobRadius ใช้งานจริงตอน escort, ลบ findNearestMob ซ้ำ, stop ยกเลิก tween กลาง, start ที่รอระบบไม่ค้าง enabled
  9) Farm/UI: จำผลรายการแร่ของหิน/โซนมอน/ช่อง Loadout/รายการในกระเป๋า แทนการไล่ใหม่ทุกครั้ง, กันชื่อ tool ตอน char เป็น nil, รีเซ็ตตอนเกิดใหม่ให้ครบขึ้น, หัวข้อหน้า UI และชื่อ Loadout ผ่านระบบภาษา TH/EN
  10) อื่นๆ: Auto Parry ไม่ถือ potion เป็นอาวุธ, ตัวจับเวลาบินใช้เวลาจริง, regen ตรวจถึงจุดหมายด้วยค่าคลาดเคลื่อนเล็กน้อย, กล่อง Yes/No อ่าน frame ล่าสุด, widgetSelectedState นับเฉพาะสถานะที่แปลว่าเลือก, Mail/ค่า config เก่าโหลดได้เหมือนเดิม

  >>> เวอร์ชันก่อนหน้า (v0.7.17 -> v0.7.18) - 2026-12-22 <<<
  1) Auto Boss: Asura's Incarnate (Island 4) บินไปจุดสร้างห้อง Workspace.Proximity.CreateParty (Gate.bossDoor) ก่อน CreateParty (หลักฐาน game_tree.txt:25022, 30168-30188) แทนการวาร์ปแล้วสร้างห้องทันที
  2) ปลด warp lock ก่อนบิน เพราะ addonTweenTo คืน false ทันทีถ้า isWarping()==true (roomLock ตั้งไว้ก่อนวาร์ป) แล้ว lock ใหม่ก่อน enterRoom ตามเดิม
  3) ไม่เจอจุดสร้างห้อง/บินไปไม่ถึงจริง = fail แล้วพักบอสตามกติกาเดิม; ปิด Auto Boss / หยุด farm / ตายระหว่างบิน = ยกเลิกโดยไม่นับรอบล้ม; ไม่แตะ Skeleton King, ไม่เพิ่ม CFG field, ไม่ hardcode พิกัด; อัปเดตข้อความ TH-EN

  >>> เวอร์ชันก่อนหน้า (v0.7.16 -> v0.7.17) - 2026-12-22 <<<
  1) Auto Boss: ให้ Asura ใช้กติกา cooldown เดียวกับ Skeleton King (ยึด Skeleton King เป็นตัวหลัก) — เจอ "already fought" หรือ remote ตอบ cooldown ก็ตั้ง cooldownUntil แล้วพักจนถึงรอบถัดไป
  2) onCooldownNow/รอบตีหลังสู้ใช้ cooldownUntil ร่วมกันทุกบอส ตัดทางลัดที่ Asura คืน "fail" และใช้แค่การพักเมื่อรอบล้มเหลวออก รวมถึงลบข้อความ bossAsuraCooldown ที่ไม่ใช้แล้ว (TH+EN)
  3) ไม่แตะเงื่อนไขอื่น: Asura ยังข้ามเสาโล่ ยังใช้ Tier แยก ยังไป Asura's Temple ด้วย Waypoint เดิม และยังไม่สั่ง summon ใดๆ จนกว่าจะได้ trace remote จริง พร้อมปรับคำอธิบายการ์ด cooldown TH-EN

  >>> เวอร์ชันก่อนหน้า (v0.7.15 -> v0.7.16) - 2026-12-22 <<<
  1) Event > Presents: แก้เก็บช้าเกิน — เพิ่ม "ความถี่ตรวจหน้ากิจกรรม (วิ, 1-60)" ค่าเริ่มต้น 2 วิ แยกจาก Claim interval 30 วิที่ของเดิมใช้ร่วมกัน
  2) worker ตัวเดิมรองรับระยะตรวจรายงาน (taskDef.interval) ตั้งให้ Present เท่านั้น งานอื่นยังใช้ Claim interval เดิม ไม่เพิ่ม remote และไม่ยิงถี่ขึ้นเอง
  3) ลูปตรวจรวมยังหน่วง 0.5 วิเหมือนเดิม (ช้าสุดราว 2.5 วิหลังปุ่มพร้อม) ปรับค่าได้จาก UI พร้อมข้อความ TH-EN

  >>> เวอร์ชันก่อนหน้า (v0.7.14 -> v0.7.15) - 2026-12-22 <<<
  1) Event > Presents: เพิ่ม "รอให้เก็บพร้อมกัน (1-3)" ให้ Auto Collect Present กด Open เฉพาะเมื่อเกมแสดงปุ่มพร้อมรับครบตามจำนวนที่ตั้ง
  2) ค่าเริ่มต้น 1 คือพฤติกรรมเดิม (มีอันเดียวก็กด) ใช้ worker/Claim interval/ปุ่มเดิม ไม่เพิ่ม timer ไม่ต้อง Start Farm และไม่แตะ Santa Gift
  3) ตั้ง 3 แล้วพร้อมไม่ครบจะรอรอบถัดไปโดยไม่กดบางส่วน ต้องเปิดหน้ากิจกรรมค้างไว้ และหยุดกดทันทีเมื่อปิด toggle พร้อม TH-EN

  >>> เวอร์ชันก่อนหน้า (v0.7.13 -> v0.7.14) - 2026-12-22 <<<
  1) Event > Presents: ย้าย Auto Claim Seasonal เดิมมาเป็น Auto Collect Present (Event UI) ใช้ config/setter/worker เดิม ไม่สร้างระบบซ้ำกับ Santa Gift
  2) กด Open1-3 เฉพาะเมื่อ Visible/Active/Interactable และหยุดกดฉบับถัดไปทันทีเมื่อปิด toggle หรือหยุดสคริปต์
  3) ใช้รอบตรวจ Claim interval เดิม รอปุ่มพร้อมตามเวลาของเกม ไม่เดาจำนวนนาทีหรือ remote ใหม่ พร้อม TH-EN

  >>> เวอร์ชันก่อนหน้า (v0.7.12 -> v0.7.13) - 2026-12-22 <<<
  1) แก้ No rock found ค้างหลังสแกนว่าง: ใช้ math.min คง lastScan เดิม ไม่เลื่อนเวลาใหม่ทุก 0.3 วิจนสแกนรอบถัดไปไม่ถึงกำหนด
  2) คงการรีสแกนประมาณ 1.5 วิเมื่อไม่มีเป้าหมาย โดยไม่สแกนทุก loop และไม่เปลี่ยน path/ตัวกรองโซน/HP/หินที่ถูกข้าม

  >>> เวอร์ชันก่อนหน้า (v0.7.11 -> v0.7.12) - 2026-12-22 <<<
  1) Auto Boss: เพิ่มตัวเลือก Asura's Incarnate (Island 4) ใช้ Waypoint ไป Asura's Temple แล้ว CreateParty(name) -> SetTier -> Activate พร้อมระบบตีเดิม
  2) แยก Tier ของ Asura ค่าเริ่มต้น 3 ออกจาก Skeleton King; ไม่ใช้ Boss Gate/เสาโล่/cooldown ของ Skeleton กับ Asura และเปลี่ยนเป้าหมายได้เมื่อปิด Auto Boss และรอบเดิมจบแล้ว
  3) รับผล remote ของ Asura เฉพาะ true หยุดขั้นตอนถัดไปเมื่อปิด feature/error และใช้ worker/การพักเมื่อรอบล้มเหลวเดิม พร้อม TH-EN

  >>> เวอร์ชันก่อนหน้า (v0.7.10 -> v0.7.11) - 2026-12-22 <<<
  1) Misc > Teleport: เพิ่มปุ่ม Waypoint แบบ Manual ไป Asura's Temple และ Town Hall ผ่าน WaypointService.RF.RequestTeleport(name)
  2) หยุด Farm/ปล่อย hover ก่อนส่งคำขอ ใช้ remote helper เดิมพร้อม timeout/TH-EN กันคำขอซ้อน และรับผลสำเร็จเฉพาะ true โดยไม่เพิ่ม loop

  >>> เวอร์ชันก่อนหน้า (v0.7.9 -> v0.7.10) - 2026-12-22 <<<
  1) Guild: เพิ่มปุ่ม Leave Guild Island แบบ Manual ผ่าน GuildService.RF.LeaveIsland โดยไม่ส่ง argument และไม่ลาออกจากกิลด์
  2) ใช้สถานะ/timeout/ตัวกันคำขอซ้อนร่วมกับ TravelToIsland พร้อม TH-EN และแสดงผลตาม Ok โดยไม่เพิ่ม loop

  >>> เวอร์ชันก่อนหน้า (v0.7.8 -> v0.7.9) - 2026-12-22 <<<
  1) Guild: เพิ่มปุ่มรีเฟรช GetBossState แบบ Manual แสดงสถานะ/Tier/Health/สมาชิก/เวลา/รางวัล และค่าที่ยังไม่ยืนยันตามค่าดิบ พร้อม TH-EN
  2) Auto Claim Mail: อ่าน GetMailbox โดยตรง รับเฉพาะ Claimable=true, Claimed=false, Expired=false และนับสำเร็จเฉพาะ Ok=true ไม่ต้องเปิด Mailbox UI
  3) ปิด toggle Mail แล้วไม่รับฉบับถัดไป; รองรับข้อมูลที่คืนตรงและรูปแบบ list ใน trace โดยไม่สั่ง Summon หรือ MarkRead อัตโนมัติ

  >>> เวอร์ชันก่อนหน้า (v0.7.7 -> v0.7.8) <<<
  1) เพิ่มเมนู Guild ถัดจาก Event พร้อมปุ่ม Teleport to Guild Island แบบ Manual ผ่าน GuildService.RF.TravelToIsland โดยไม่ส่ง argument
  2) ใช้ UI/ภาษา TH-EN/remote helper เดิม แสดงสถานะตาม Ok และกันกดซ้ำระหว่างรอ โดยไม่แตะ Auto Guild เดิม

  >>> เวอร์ชันก่อนหน้า (v0.7.6 -> v0.7.7) <<<
  1) เพิ่มหน้าโหลด Dark Red พร้อม G และเปอร์เซ็นต์ตามขั้นตอน init จริง; แสดงหน้าหลักเมื่อครบ 100% และแจ้ง error โดยไม่แสดงว่าสำเร็จ
  2) คืนเฟรมตาม budget 8ms ระหว่างสร้าง UI/อ่าน index/เรียน rarity และไม่สแกนแร่เต็มซ้ำระหว่างโหลด
  3) รอ startup เสร็จก่อนเริ่ม worker อิสระ; cleanup หน้าโหลด/หน้าต่างที่ยังสร้างไม่ครบเมื่อ error หรือรันใหม่
  4) เปลี่ยนโลโก้บน header และปุ่มลอยเป็นอักษร G โดยคง drag/hide/show เดิม

  >>> เวอร์ชันก่อนหน้า (v0.7.5 -> v0.7.6) <<<
  1) Movement กลางเขียน CFrame ก่อนกล้องอัปเดต และเทียบ desync กับตำแหน่งที่เขียนเฟรมก่อน ไม่ใช่ตำแหน่งล่วงหน้า
  2) Frostbound tween ผ่าน CFrameValue แทน Root ตรงๆ: ปล่อย hover เดิม, คง rotation, เขียนตำแหน่ง/ล้าง velocity ทุกเฟรม และค้างปลายทางจนไปต่อหรือหยุด
  3) เมื่อ movement อื่น/regen รับช่วงหรือเกมย้ายตัวจริง จะปล่อย tween ของ Frostbound ไม่เขียนตำแหน่งแข่งกัน; cleanup binding/value ตอนยกเลิก
  4) Regen ตั้งเป้าหมายให้ render ขยับทุกเฟรมแทนการกระโดดทุก 0.1 วิ โดยคง HP 30/90 และการกลับระดับเดิม

  >>> เวอร์ชันก่อนหน้า (v0.7.4 -> v0.7.5) <<<
  1) Frostbound: Tracker ขึ้น Go through the big doors ให้บินไปประตู Stage 2 ตาม path ที่ยืนยันก่อน แล้วค่อยไปปกป้อง Christmas Tree
  2) ใช้ flyTo/modelPart เดิม; ประตูยังไม่โหลดหรือบินไม่ถึงจะไม่ข้ามไปต้นไม้ และเพิ่มสถานะ TH/EN

  >>> เวอร์ชันก่อนหน้า (v0.7.3 -> v0.7.4) <<<
  1) เพิ่มเมนู Event / อีเวนต์ ถัดจาก Raid & Dungeon โดยคง Dark Red เดิม
  2) ย้าย Auto Collect Present (Santa Gift) และ timeout จาก Monster ไป Event > Presents
  3) ย้าย Frostbound พร้อมสถานะ/Retry/ความยาก/จำนวนคน/ระยะ Sleigh จาก Raid & Dungeon ไป Event > Frostbound โดยใช้ addon/config/callback เดิม

  >>> เวอร์ชันก่อนหน้า (v0.7.2 -> v0.7.3) <<<
  1) แก้ UI ยังเทา/ขาวจาก config เก่าที่โหลด Aether/Light ทับ Dark Red: ย้ายธีมเก่าไป Dark Red ครั้งเดียว และเซฟ uiThemeMigrated
  2) หลังย้ายแล้วเลือกธีมอื่นได้และจำค่าตามเดิม โดยไม่ล้าง config ของฟีเจอร์อื่น

  >>> เวอร์ชันก่อนหน้า (v0.7.1 -> v0.7.2) <<<
  1) ปรับ UI เดิมให้เป็น sidebar แนว Dummy โดยไม่ใช้ library ภายนอก: เมนูหลักซ้าย, ชื่อหน้าด้านบน, subtab แนวนอน และแถบเลือกสีแดง
  2) คง Dark Red และทุกเมนู/feature/TH-EN; โหลด palette ตาม config ก่อนสร้าง component
  3) การ์ดมน 10px + padding 16px, Start เป็นปุ่มหลัก, ปุ่มรองสีเรียบ, focus ชัด และพื้นที่กด 44-48px
  4) ปรับ layout ตาม viewport: sidebar แบบ compact บนจอแคบ, คง label ของเมนู, ฟอนต์มือถือ 16px, dropdown/search ไม่ทับพื้นที่ส่วนหัว

  >>> เวอร์ชันก่อนหน้า (v0.7.0 -> v0.7.1) <<<
  1) รวม Noclip ของ Farm / Frostbound / Misc เป็น Addons.collision แยกเจ้าของ คืน CanCollide เมื่อเจ้าของสุดท้ายหยุด และตัด connection ตอนปิดสคริปต์
  2) Sell / Forge / Claims / Dungeon ใช้ Addons.gameUi ร่วมกัน; สกิล Farm / Frostbound / Boss / Raid ใช้ skillUse ชุดเดียว
  3) ใช้ allTools / equipTool / monsterPart / monsterAlive เดิมแทนชุดซ้ำ โดยคงตัวกรองเครื่องมือและมอนเฉพาะ feature
  4) รวม finder/cache ของ remote และ InvokeServer/FireServer ผ่าน invokeWithTimeout พร้อม timeout โดยคงชื่อ remote และ args เดิม
  5) attackMonster ใช้ combatAttack ร่วมกับ Frostbound โดยยังพักให้ addon, รีเซ็ต timeout ระหว่างพัก, เก็บ hover และ skip มอนเมื่อหมดเวลา
  6) ลบชุด Frostbound เก่าใน Raid ที่ไม่มีจุดเรียกและ if false ที่ปิดเส้นทางเก่า; stage/priority/config/ธีมเดิมยังคงอยู่

  >>> เวอร์ชันก่อนหน้า (v0.6.22 -> v0.7.0) <<<
  1) ธีม Dark Red (default): เพิ่ม preset "Dark Red" + ตั้งเป็นค่าเริ่มต้น (dropdown เรียง Dark Red ก่อน)
  2) ไล่บั๊กจาก audit ทั้งไฟล์ (เฉพาะส่วนที่แก้ได้โดยไม่ต้องเดาชื่อ remote):
     - Addons.dungeonBusy/raidBusy: เลิก fallback isActive (แค่เปิดสวิตช์ไม่บล็อก farm/addon อื่นแล้ว)
     - nodeRarity: คืนค่าเฉพาะ ValueBase ชื่อ Rarity/RarityValue (เดิม StringValue ไหนก็กลายเป็น rarity)
     - readRockOres.walk: recordRarity(c.Name, cr) แทน o.Name (ชื่อ container)
     - guiSignalClick (ทั้ง 2 ชุด): ยิงเฉพาะตอนมี getconnections จริง (เดิม firesignal คืน true แม้ไม่มี listener)
     - acceptResult: ใช้ค่า verify (Stash ไม่ลดลงจริง = ไม่ถือว่าขายสำเร็จ ให้ fallback ลอง)
     - minigamePerfectResult: คืน StartTime + RequiredTime (เดิมสูตรคืนค่าผิด)
     - sellInterval: ใช้ wallNow() (tick/os.time) แทน os.clock (CPU time)
     - stash.counts: parse "1.5k"/"2m"/"1,234" ถูกต้อง + คืน nil เมื่ออ่านไม่ได้; wantEssence/Rune/Quest/Consumables และ canUiOre ไม่ถือ nil = "มีของ"
     - autoLoadIndex.sync: pcall กัน indexLoading ค้าง true ถ้า loadWorldIndexItems error
     - scanRocks ไม่มีหิน: รีสแกน ~1.5 วิแทน rebuild ทุก 0.3 วิ
     - doHit: backoff 1 วิหลัง remote error/timeout
     - dungeon attemptEnter verify: ใช้ DungeonReturn เท่านั้น (DungeonSealed = prompt ทางเข้าด้านนอก)
  3) TODO(Garnt) ค้างไว้ (ต้องยืนยันก่อน): ชื่อห้อง dungeon index อื่น / ชื่อห้อง Abyss-Raid "Tower Of Hell"-"Eclipse Temple" / Search ตอบ nil = accept หรือ fail / Perks อยู่ workspace หรือ PlayerGui
  4) ไม่แก้ (การตัดสินใจเดิม/ต้องตัดสินใจก่อน): Auto Mold ทำงานตามสวิตช์ Mold อย่างเดียว (v0.4.6 ตั้งใจ), POTIONS 4 ตัวไม่มี config เลือก, selectSellRarityChips heuristic

  >>> เวอร์ชันก่อนหน้า (v0.6.21 -> v0.6.22) <<<
  1) Auto Frostbound Stage 3 ค้างรอเวลาจบหลังเวลาปกป้องต้นคริสต์มาสหมด:
     - getTreeTimerText คืน nil เมื่อ Count เป็น "" (เกมล้างข้อความทิ้งหลังเวลาหมด) เดิมคืน "" -> timerText ~= nil ตลอด
       เลยไม่เข้า branch "แถวหายไป" (เช็คแค่ nil) -> timerDone ไม่เคย true
     - เพิ่ม log ตอนตัวจับเวลาหายไป/ว่างหลังเคยเห็น

  >>> เวอร์ชันก่อนหน้า (v0.6.19 -> v0.6.20) <<<
  1) Home: Start/Stop + สถานะ + ภาษา + mode อยู่หน้า Home (Setting เหลือ Targeting & Move, Themes)
  2) Sell: ย้าย Auto Potion ไปแท็บ Sell (SubTab "Potion")
  3) Raid: ย้าย Auto Boss มารวมกับ Raid (Tower of Hell) + ลบ dropdown โหมด Raid/Abyss (Abyss มี SubTab แยกอยู่แล้ว)
  4) Mine: ย้าย Auto Comet ไปแท็บ Mine (SubTab "Auto Mine"); Monster > Parry & Comet เหลือ Parry + Santa

  >>> เวอร์ชันก่อนหน้า (v0.6.18 -> v0.6.19) <<<
  1) Auto Reroll Race: สลับ arg ให้ตรง trace เกมจริง — เกมเรียก RaceService.RF.Reroll(arg1, currentRace)
     trace: {"Krampus","Undead"} -> {"Elf"} (args เดิมของเราส่ง {currentRace, target} -> เซิร์ฟเวอร์คืน nil)
     - args = { pickArg1(), cur } โดย cur = Sell.RaceUI.CurrentRace (ตัด RichText tag แล้ว)
     - arg1 = เผ่าเป้าหมายตัวแรกใน raceTargets (fallback rerollArg; default "Krampus" = ที่เกมส่งตอนไม่เลือก)
     - migrate ค่า rerollArg "Human" ที่เคยเซฟไว้ -> "Krampus"

  >>> เวอร์ชันก่อนหน้า (v0.6.17 -> v0.6.18) <<<
  1) Auto Reroll Race: แก้เผ่าปัจจุบันที่ส่งเป็น arg 1 — ป้าย Sell.RaceUI.CurrentRace เป็น RichText
     (Text='<font color="rgb(123,189,246)">Undead</font>') เดิมส่ง tag ติดไปด้วยจนเซิร์ฟเวอร์ไม่รู้จักชื่อเผ่า
     - เพิ่ม stripRich() ตัด tag <...> ใน currentRace() + parseReturned()
     - log เพิ่ม ret= (ค่าดิบที่ remote คืนมา) ไว้ไล่ต่อถ้ายังไม่ทำงาน

  >>> เวอร์ชันก่อนหน้า (v0.6.16 -> v0.6.17) <<<
  1) เรียงตัวเลือกใน dropdown ตามระดับความแรร์ Common < Uncommon < Rare < Epic < Legendary < Mythic < Relic < Exotic < Divine
     - Sell: rarity dropdown เรียงตาม rank (เดิมเรียงตัวอักษร)
     - Ore: ore dropdown (mine) + forge ore dropdown เรียงตาม rarity ที่เรียนจาก ReplicatedStorage.Data.Ore ก่อน แล้วค่อยตัวอักษร
     - Race: getRaceList เรียงตาม % โอกาสบนป้ายเกม (เช่น Human 34.3% -> Krampus 0.1%) = ธรรมดา -> แรร์
     - เผ่าที่ไม่อยู่ในลิสต์เกม / แร่ที่ยังไม่รู้ rarity ต่อท้ายตามตัวอักษร

  >>> เวอร์ชันก่อนหน้า (v0.6.15 -> v0.6.16) <<<
  1) Auto Reroll Race: แก้ให้ตรง trace จริงของเกม RaceService.RF.Reroll(currentRace, targetRace) -> {"Undead"}
     - arg ที่ 2 ใช้เผ่าเป้าหมายตัวแรกใน raceTargets (เดิมส่ง "Human" ค้างทุกครั้ง)
     - อ่านผลจากค่าที่ remote คืนมาก่อน แล้วค่อย fallback ไป Sell.RaceUI.CurrentRace
     - หน่วงระหว่าง reroll สุ่ม ±20%

  >>> เวอร์ชันก่อนหน้า (v0.6.14 -> v0.6.15) <<<
  1) จัดแท็บเมนูใหม่: Home > Mine > Forge > Monster > Raid & Dungeon > Sell > Setting > Misc
     - เพิ่มแท็บ Forge: รวม SubTab Forge, Forge Steps, Craft, Runes, Enhancer, Accessories (ย้ายจาก Misc)
     - รวมแท็บ Raid + Dungeon เป็นแท็บ "Raid & Dungeon" (SubTab: Raid, Frostbound, Abyss, Dungeon, Multi-Activity)
     - เพิ่มแท็บ Setting: SubTab General (Start Farm/สถานะ/ภาษา) + Targeting & Move (tween speed/attack side/offset จาก Mining) + Themes
     - Misc เหลือ Claims, Extras, Race; เปลี่ยนชื่อ tab เป็น Mine / Forge / Sell / Setting / Misc (& TH)

  >>> เวอร์ชันก่อนหน้า (v0.6.13 -> v0.6.14) <<<
  1) Auto Santa Gifts: เปิดแล้วไม่บินเก็บ
     - เลิกบล็อกด้วย Addons.dungeonBusy()/raidBusy() (fallback ไป isActive = แค่เปิดสวิตช์ Dungeon/Raid ก็ค้าง)
       ใช้ dungeon.isBusy / raid.isBusy ตรงๆ และเลิกเช็ค boss.shouldRun (ให้ตรงกับ Auto Comet)
     - เลิกกรอง Transparency ของ Box (Box อาจเป็น hitbox โปร่งใส ทำให้ findGifts คืนลิสต์ว่าง)
     - ข้าม Model ชื่อมีคำว่า "Collected" (GiftCollected ที่ค้างในโฟลเดอร์)
     - เปิดสวิตช์แล้วพิมพ์สถานะ [AutoSanta] ลง console ครั้งเดียว (farm/folder/gifts/ตัวบล็อก) ไว้ไล่ปัญหา

  >>> เวอร์ชันก่อนหน้า (v0.6.12 -> v0.6.13) <<<
  1) เพิ่ม Auto Santa Gifts (addon ใหม่ section "3b) AUTO SANTA GIFTS"):
     - เฝ้า workspace.Debris.SantaGifts ถ้ามีลูก(Model/Part: Gift2, Gift3, ...) ให้บินไปชน Box เพื่อเก็บก่อนงานอื่น
     - ทำงานตอนกด Start Farm เหมือน Auto Comet; หยุดรอ Comet/Boss/Potion/Forge/ขาย/Dungeon/Raid
     - ชนแล้วไม่หายภายใน santaGiftTimeout (5-120 วิ) = ข้ามชิ้นนั้น
     - การ์ด Auto เก็บ Santa Gift + Santa Gift timeout ในแท็บ Monster > Parry & Comet (TH/EN)

  >>> เวอร์ชันก่อนหน้า (v0.6.11 -> v0.6.12) <<<
  1) Auto Claim: แก้ให้ตรงของจริงตาม trace/UI ของเกม
     - Mail: เดิมเรียก MailService.RF.ClaimAll (ไม่มีจริง) -> อ่าน guid จาก Mailbox.Window.Frame.InfoSection.List
       แล้วเรียก MailService.RF.Claim(guid) ทีละฉบับ (เซิร์ฟเวอร์คืน {{Message="Claimed!", Ok=true}})
     - Seasonal Event: เดิมเรียก SeasonalEventService.RF.ClaimAll (เดา) -> กดปุ่ม
       PlayerGui.EventPageV2.Window.Frame.Content.Frostforge.Pages.Hearth.Open1..3
     - ทุก task ตีความผล {Ok, Message} จริง (claimReply/claimCall): นับเฉพาะ Ok == true เป็นสำเร็จ

  >>> เวอร์ชันก่อนหน้า (v0.6.10 -> v0.6.11) <<<
  1) ยังค้างหลัง Retry ที่ getObjectivesText (log: addText <- getObjectivesText <- flyTo <- stepEscortSleigh):
     - getObjectivesText: throttle อ่าน UI ถี่สุด 0.25 วิ (cache ข้อความ) + logWarn ถ้าเรียกครั้งเดียวใช้เกิน 1 วิ
     - stage 2: flyTo ไป Sleigh ใช้ shouldContinue แค่ isRunning/isPlayerAlive (เลิกอ่าน tracker UI ทุก 0.05 วิ)

  >>> แก้อะไรไปในเวอร์ชันก่อน (v0.6.9 -> v0.6.10) <<<
  1) แก้ Frostbound ค้างทั้งเกมหลังกด Retry (stack ค้างที่ getObjectivesText -> objs:GetDescendants()):
     - getObjectivesText: cache รายการ descendant ของ Objectives ต่อ container (invalidate เมื่อ DescendantAdded/Removing)
       เลี่ยง GetDescendants() + pcall ต่อ descendant ทุกครั้งที่ poll (loop หลัก / flyTo shouldContinue ทุก 0.05 วิ)
     - stepRetry: ปล่อย hover/noclip ของ ms (Addons.ms.cancelTween) + cancelTween ก่อนโหวต Retry
       แล้วรอรอบใหม่นิ่ง ~1.5 วิหลัง tracker รีเซ็ต ก่อนวน loop ไปตีมอน/อ่าน UI รอบใหม่

  >>> แก้อะไรไปในเวอร์ชันก่อน (v0.6.8 -> v0.6.9) <<<
  1) ใช้สกิลตอนตีมอน (Auto Farm + Frostbound combatAttack) แก้ปุ่มสกิลให้ตรง path จริงของเกม:
     - หาปุ่มจาก PlayerGui.Main.Screen.SkillKeybinds.SkillA / SkillB ก่อน (fallback ค้นทั้ง PlayerGui)
     - ยิงทั้ง Activated และ MouseButton1Click (เดิมยิงแค่ Activated) + fallback VIM click / กดคีย์ Z-X

  >>> แก้อะไรไปในเวอร์ชันก่อน (v0.6.7 -> v0.6.8) <<<
  1) Auto Frostbound ตีมอน/บอสด้วยวิธีเดียวกับ Auto Farm:
     - เพิ่ม Addons.ms.combatAttack: tween เข้าจุดยืนด้านที่เลือก (attackSide/Offset) + หันหน้าล็อก yaw (pitch ตามด้าน)
       + ยิง ToolActivated/skill ระหว่าง tween (critFn ใน hoverConn ทำงานแม้ addonBusy ระหว่าง combatActive)
     - engageTarget ของ Frostbound เรียก combatAttack (มี fallback เป็นวิธีเก่าถ้า Addons.ms ไม่มี)
  2) Stage 2 (Sleigh): หา/ตีมอนรอบๆ ก่อน -> มอนหมดค่อยบินไปชิด Sleigh (ไม่บินตาม Sleigh ตลอดเวลาแล้วรอให้มอนมาอยู่ใกล้)

  >>> แก้อะไรไปในเวอร์ชันก่อน (v0.6.6 -> v0.6.7) <<<
  1) Auto Raid / Abyss สร้างห้องผ่าน remote แทนการกด prompt:
     - MatchmakingService.RF.Search(name, diff, size, 0) แล้วรอวาร์ปเข้า arena
     - Raid = "Eclipse Temple" (diff 1-5, size 1-4)
     - Abyss = "Tower Of Hell" (diff 1-15, size 1-4)
     - ถ้า Search ล้มเหลว/ไม่พบ remote -> fallback ไปกด ProximityPrompt เดิม
  2) เพิ่มช่องตั้งค่าใน UI: Raid > ความยาก/จำนวนคน, Abyss > ความยาก/จำนวนคน (บันทึกใน config)

  >>> แก้อะไรไปในเวอร์ชันก่อน (v0.6.4 -> v0.6.5) <<<
  1) เขียน UI ใหม่ สไตล์ minimal ขอบมน:
     - ธีม Aether ใหม่: พื้น/การ์ด/ช่องกรอก โทนเทาเข้มเรียบ ขอบบางจาง
     - มุมมนขึ้นทุกส่วน: หน้าต่าง 20, การ์ด 16, ปุ่ม/ช่องกรอก/ดรอปดาวน์ 12,
       แถบแท็บ/แท็บหลัก/แท็บย่อยเป็นแคปซูลมน, ช่องค้นหาเป็นวงมน
     - ปุ่มหลักไม่มีเส้นขอบ, slider/ปุ่มเลื่อนหนาขึ้น, modal/การ์ดตัวเลือกมนขึ้น
  2) จัดเรียงแท็บใหม่ตามลำดับ: หน้าหลัก > ขุดหิน (Mine) > มอนสเตอร์ (Monster) > เรด (Raid) > ดันเจี้ยน (Dungeon) > ขายแร่ (Sell) > อื่นๆ (Misc)
     - Monster: Auto Farm / Parry & Comet / Boss & Potion
     - Raid: Frostbound (ย้ายจากแท็บแยกเดิม) / Raid / Abyss / Multi-Activity
     - Dungeon: Dungeon
     - Misc: Claims / Forge / Forge Steps / Extras / Craft / Runes / Enhancer / Accessories / Race / Themes

  >>> เวอร์ชันก่อนหน้า (v0.6.3 -> v0.6.4) <<<
  1) top/side/bottom ใช้จุดกึ่งกลางเป้าเป็นหลัก:
     - หิน: จุดกึ่งกลาง = pivot ของ model (เช่น Workspace.Rocks.Island3RedCave:GetChildren()[19]["Medium Red Crystal"])
     - มอน: จุดกึ่งกลาง = part ของมอน (monsterPart)
     - จุดยืน = จุดกึ่งกลาง + offset studs XYZ ตามด้าน: top = เหนือ (+|Y|), bottom = ใต้ (-|Y|),
       side = ข้างแนวนอน (ใช้ X/Z เป็นระยะข้าง ถ้า X/Z=0 ใช้ |Y| ตามทิศจากจุดกึ่งกลางไปทางตัวละคร)
     - หันทั้งตัวเข้าหาจุดกึ่งกลาง (ขุดหินใช้โหมด aim = lookAt ตรงไปจุดกึ่งกลาง ก้ม/เงยตามตำแหน่งเอง;
       ตีมอนยังล็อก yaw คงที่ + เอียงตามด้านเหมือนเดิม)
  2) hoverConn critFn: รองรับค่า 3 เป็น "aim" = หัน 3D ไปจุด look (มี up vector กัน NaN ตอนมองตรงลง/ขึ้น)
  3) moveTo(part, goalPos) รับจุดหมายตรงๆ แทน offset คงที่

  >>> เวอร์ชันก่อนหน้า (v0.6.2 -> v0.6.3) <<<
  1) เพิ่มตั้งค่าในแท็บขุดหิน > TARGETING & MOVE:
     - "ด้านที่ตี / ขุด" เลือกได้: ข้างบน (rotate ลง 90°) / ข้าง (หันแนวนอน) / ข้างล่าง (rotate ขึ้น 90°)
     - "ระยะ offset studs (X/Y/Z)" ปรับ -50..50 studs (ใส่ค่าลบได้)
     - ใช้ทั้งตีมอน (attackMonster) และขุดหิน (ติดคริ + ไม่ติดคริ)
  2) ลบ config monsterHeight เดิม (แทนด้วย attackOffsetY ค่าเริ่มต้น 5, attackOffsetX/Z = 0, attackSide = top)
  3) critFn ใน hoverConn: รับค่า pitch เป็นองศา (-90 ลง / +90 ขึ้น / 0 แนวนอน) แทน flag pitchDown

  >>> เวอร์ชันก่อนหน้า (v0.6.1 -> v0.6.2) <<<
  1) Farm Monster (attackMonster) หน้าจอสั่นตอนตีมอน:
     - สาเหตุ: ตอนลอยเหนือมอนพอดี (x0 z0) ทิศ yaw คำนวณจากตำแหน่งมอนทุกเฟรมมี noise < 0.05
       -> yaw กระโดดไปมา ตัวละครหมุนสะบัด กล้องที่ติดตัวเลยสั่น
     - ล็อก yaw คงที่ตอนเริ่มตี (faceDir + จุดอ้างอิง faceFar ไกลๆ) -> ตัวละคร/กล้องไม่สั่น

  >>> เวอร์ชันก่อนหน้า (v0.6.0 -> v0.6.1) <<<
  1) Farm Monster (attackMonster) หันหน้าตัวละคร: จากหันแนวนอน (flat) เป็น rotate ตัวละครลง 90 องศา
     - critFn คืนค่าเพิ่ม flag pitchDown -> hoverConn ทำ CFrame.lookAt(pos, flat) * CFrame.Angles(-90 องศา, 0, 0)
       ให้ทั้งตัวละครหันหน้าชี้ลงหามอนที่อยู่ใต้หัว (x0 y5 z0) แทนการหันแนวนอน

  >>> เวอร์ชันก่อนหน้า (v0.5.9 -> v0.6.0) <<<
  1) Farm Monster (attackMonster):
     - ตีไปพร้อมกับ tween เลย ไม่บินไปถึงมอนแล้วหยุด tween เพื่อตี
     - จุดบินไปตี: บนหัวมอน offset x=0, y=5 (CFG.monsterHeight), z=0 studs (เดิม +7 บนหัว)
     - บังคับหันหน้าตัวละครแบบเดียวกับขุดติดคริ (critFn ใน hoverConn):
       tween เข้าจุดเป้า + หันหน้าแนวนอนเข้าหามอนทุกเฟรมด้วย CFrame.lookAt(pos, flat)
       (เลิกใช้คำนวณ upVector เอง)

  >>> เวอร์ชันก่อนหน้า (v0.5.8 -> v0.5.9) <<<
  1) Config ย้ายไปอยู่ใน folder Garnt ใน workspace: Garnt/ForgeMineSell_config.json
     - สร้าง folder Garnt ให้อัตโนมัติ (makefolder) ถ้ายังไม่มี
     - ไฟล์ config เก่าที่อยู่ root workspace ยังอ่านค่าให้ครั้งแรกแล้วเซฟย้ายไปที่ใหม่
     - executor ที่ไม่มี makefolder/isfolder จะเซฟที่ root เหมือนเดิม

  >>> เวอร์ชันก่อนหน้า (v0.5.7 -> v0.5.8) <<<
  1) Farm Monster (attackMonster): บินไปบนหัวมอน (+7 stud) แล้วหันทั้งตัวเข้าหามอน
     - แก้ CFrame.lookAt พังตอนอยู่บนหัวมอนพอดี (ทิศมองลงตรงๆ ขนานกับ up -> NaN ตัวค้าง/ตีไม่โดน)
       ใช้ UpVector/LookVector แนวนอนของท่าเดิมเป็น up แทน
  2) ลบ config monsterBack (ยืนตีด้านหลังมอน) ที่ไม่ได้ใช้แล้วออก

  >>> เวอร์ชันก่อนหน้า (v0.5.6 -> v0.5.7) <<<
  1) Regen (HP <= 30% ลอยขึ้น Y=80): เลือดถึง 90% แล้วบินลงกลับระดับเดิมก่อนปิด regenActive
     (เดิมแค่ปิด flag -> hoverCF ค้างที่ Y=80 ตัวละครลอยค้างไม่ลง); จำตำแหน่ง regenLastPos ตอนเริ่มขึ้น

  >>> เวอร์ชันก่อนหน้า (v0.5.5 -> v0.5.6) <<<
  1) Auto Frostbound: เช็ค stage ปัจจุบันจาก ContentText ใน tracker (detectStageFromTracker) แทนการไล่ลำดับ stage ตายตัว
     - main loop อ่าน tracker แล้วเรียก step ของ stage นั้น (2 Sleigh / 3 Christmas Tree / 4 Frozen Cave / 5 Workshop Save)
  2) Stage 4: "Go through the frozen cave" -> บินไปประตูฝั่ง Right (Door.DoorAnim.Right:GetChildren()[2]:GetChildren()[8])
     ต่อด้วยบินไปจุดรอบอสเกิด Stone:GetChildren()[199] (uneven terrain) รอ Lava Golem เกิด
     แล้วบินเข้าตีบอสโดยใช้จุด <Boss>.LavaGolem.UpperTorsoScarf (บังคับหันหน้าเข้าหาบอสระหว่างตี)
  3) Stage 5: tracker ขึ้น "Workshop Save..." -> auto retry ทันทีแล้ววน loop ใหม่

  >>> เวอร์ชันก่อนหน้า (v0.5.4 -> v0.5.5) <<<
  1) Auto Frostbound Stage 3: ถ้า ContentText ใน tracker ขึ้น "Hold out until the attack ends" = อยู่ใน stage 3 แล้ว
     - Stage 2: เจอข้อความนี้ก็จบ stage 2 ทันที (ไม่ต้องรอ "Go through the big doors" อย่างเดียว)
     - Stage 3: จำว่าเคยเห็นข้อความนี้ แล้วคุ้มกัน Christmas Tree ต่อ (ตีมอนรอบต้น + บินกลับต้น)
       ถ้าข้อความเปลี่ยนเป็น "Go through the frozen cave" (ของ stage 4) ถือว่าการป้องกันจบ

  >>> เวอร์ชันก่อนหน้า (v0.5.2 -> v0.5.3) <<<
  1) Auto Frostbound Stage 4: ถ้า ContentText ใน Objectives ขึ้น "Go through the frozen cave"
     บินไปที่ Door.DoorAnim.Left:GetChildren()[2]:GetChildren()[8] (ใน Terrain.Meshes.Stone:GetChildren()[2].Folder.Door)
     ถ้าข้อความไม่ใช่/หาจุดไม่เจอ ใช้ประตูบอสเดิม (getBossDoorPart) เหมือนก่อน

  >>> เวอร์ชันก่อนหน้า (v0.5.1 -> v0.5.2) <<<
  1) Auto Frostbound Stage 2: ขับด้วยข้อความ ContentText ใน Objectives แทน %/big door เดิม
     - Get close to the sleigh to move it -> บินไปชิด Sleigh["Cube.022"]
     - Enemies are blocking the sleigh!   -> ตีมอนที่เกิดรอบ Sleigh จนหมด
     - Go through the big doors           -> จบ Stage 2 เข้า Stage 3

  >>> เวอร์ชันก่อนหน้า (v0.5.0 -> v0.5.1) <<<
  1) แก้ type error ที่ Luau ฟ้อง (ไม่เปลี่ยนพฤติกรรม ยกเว้นข้อ 2):
     - new() คืนค่า any, hrp() ในทุกโมดูลคืนค่า any, charParts()/forgeStation() คืนค่า any -> เคลียร์ UnknownField/Magnitude บน Instance
     - c:Fire() บน RBXScriptConnection (getconnections) แคสต์เป็น any ก่อนเรียก (executor เท่านั้นที่มี Fire)
     - กัน clearConfirmAt เป็น nil ก่อนลบเวลา (Stage 2/3), เก็บ getHRP() ลงตัวแปรก่อนใช้ .Position (Stage 3)
     - original: any ใน hook forge, แคสต์ circle/frame เป็น GuiObject ตอนอ่าน .Size
  2) win:onUnloaded(...) แทน win.onUnloaded(...) (เดิมกำหนดเป็นเมธอดแบบ : เลยไม่เคยลงทะเบียน callback จริง)

  >>> เวอร์ชันก่อนหน้า (v0.4.9 -> v0.5.0) <<<
  1) Auto Frostbound Stage 3: getChristmasTreePos อ่านตำแหน่งจากต้นคริสต์มาสตัวจริง
     (Christmas Tree:GetChildren()[5].Cube) แทน pivot ของ model ใช้เป็นจุดบินไป/กลับและจุดค้นมอนรอบต้น

  >>> เวอร์ชันก่อนหน้า (v0.4.8 -> v0.4.9) <<<
  1) Auto Frostbound: ทำตาม 5 stage ที่เขียนไว้หัวโมดูล
     - Stage 2 บินไป/กลับตำแหน่ง Sleigh จริง (Sleigh, Path.Sleigh) แทนการเกาะจุดคงที่ (0,5,0) ซึ่งเหลือเป็นจุดสำรอง
     - Stage 3 หมดเวลาแล้วเคลียร์มอนที่เหลือทั้งหมดใน Living ก่อนจบ และบินกลับต้นคริสต์มาสหลังเคลียร์มอน
     - Stage 4 หา Lava Golem รองรับเลขต่อท้ายทุกรูปแบบ (ไม่ฮาร์ดโค้ด "Lava Golem234")
     - Main loop ไล่ stage 2 -> 3 -> 4 ตามลำดับ stage ไหนยังไม่จบให้ลอง stage เดิมซ้ำ (ไม่วนกลับไป stage 2)
       หลุดออกจากดันเจี้ยนกลางทางค่อยกลับไปสร้างห้องใหม่ แล้วปิดท้ายด้วย stage 5 Retry

  >>> เวอร์ชันก่อนหน้า (v0.4.7 -> v0.4.8) <<<
  1) uiRefs ย้ายออกมาเป็น local ระดับไฟล์: updateSellTimerText เรียก uiRefs.sellTimerLabel ได้จริง (เดิม uiRefs อยู่ใน buildGui
     เลยเป็น global nil -> pcall กลืน error ข้อความขายถัดไปไม่เคยอัปเดต)
  2) Comet: forward declare bossBusy ก่อน checkTimeout (เดิม checkTimeout เรียก global nil -> error ทุกครั้งที่เช็ค timeout)
  3) Auto Boss: เอา argument เกิน (true) ของ flyTo ออก ให้ตรงกับ flyTo(targetPos, stopDist, timeout, extraCheck)

  >>> เวอร์ชันก่อนหน้า (v0.4.6 -> v0.4.7) <<<
  1) เพิ่ม Auto Reroll Race: เรียก RaceService.RF.Reroll ซ้ำจนได้เผ่าใน dropdown (อ่านเผ่าจาก Sell.RaceUI.CurrentRace
     รายชื่อเผ่าจาก Sell.RaceUI.RaceMain.RaceList) ข้อความสถานะผ่านระบบภาษา TH/EN
  2) ปิดสคริปต์แล้วเก็บกวาดครบ: ms.stop เรียก stop ของ frostbound/extras/multi/race ด้วย (เดิมหลุด 4 ตัว)
  3) mineRock: เช็คระยะถึงจุดตี/จุดคริกก่อนยิงToolActivatedทุกครั้ง หลุดระยะ (พักให้ addon/ถูกมอนผลัก) ให้เข้าใกล้ใหม่ก่อน
  4) Auto Boss enterRoom: CreateParty/SetTier/Activate คืน false หรือ {success=false/ok=false} ถือว่าล้มเหลว
  5) Auto Frostbound: Stage 2 ถึง 100% แต่ยังไม่ยืนยันมอนตายหมดไม่ถือว่าจบ (return false รอ retry)
     useSkill ตั้ง cooldown เฉพาะตอนยิงสำเร็จ; findKnitRemote/getRemote แคช remote; skipped/skipHP เป็น weak table
  6) Auto Parry: ตั้ง Addons.toolSwapUntil ก่อน equipTool ใน ParryWindow (กัน main แย่งหยิบที่ขุดระหว่าง yield)
  7) saveConfig/loadConfig เก็บ autoMulti, multiAbyssMin, multiDungeonMin ด้วย (เดิมหลุดหายตอนโหลดใหม่)

  >>> เวอร์ชันก่อนหน้า (v0.4.5 -> v0.4.6) <<<
  1) Auto Mold: เอาเงื่อนไข Auto forge เปิด + Start Farm ออก เคาะ Mold เมื่อสวิตช์ Mold เปิดและตัวละครยังไม่ตายเท่านั้น

  >>> เวอร์ชันก่อนหน้า (v0.4.4 -> v0.4.5) <<<
  1) Auto Mold: ยิงหลายทางพร้อมกัน (fireclickdetector + firesignal MouseClick + getconnections) ไม่ใช้เมาส์จริง
     log 3 คลิกแรกบอกว่าทางไหนติด + ระยะถึง Mold + ลิสต์ remote ที่ชื่อมี mold/forge (ไว้ดูว่าเกมใช้อะไร)

  >>> เวอร์ชันก่อนหน้า (v0.4.3 -> v0.4.4) <<<
  1) Auto Mold: เลิกคลิกเมาส์จริงบนจอ เปลี่ยนเป็นยิง ClickDetector ของ Mold แบบ remote (fireclickdetector) อย่างเดียว

  >>> เวอร์ชันก่อนหน้า (v0.4.2 -> v0.4.3) <<<
  1) Auto Mold: ถ้า Mold อยู่ในจอผู้เล่น คลิกบนหน้าจอที่กลาง Cube ของ Mold (เหมือนผู้เล่นคลิกเอง)
     ไม่อยู่ในจอหรือคลิกจอไม่ได้ ใช้ ClickDetector ตรงๆ แบบเดิม และยิง ClickDetector ซ้ำทุกครั้งที่ 3

  >>> เวอร์ชันก่อนหน้า (v0.4.1 -> v0.4.2) <<<
  1) ขายผ่าน UI เช็ค addonBusy() อีกรอบก่อนตั้ง sellRunning (เดิมเริ่มซ้อนกับ forge/potion/comet/boss ได้)
  2) Auto Mold กับ Auto Hammer (SwordGlow) ทำงานเฉพาะตอนเปิด Auto forge + กด Start Farm
  3) Forge รอถ้า sell กำลังทำงาน (sellBusy)

  >>> เวอร์ชันก่อนหน้า (v0.3.1 -> v0.4.0) <<<
  1) รวม Auto Parry + Auto Boss + Auto Comet เข้าสคริปต์เดียว (ท้ายไฟล์) คุยกันผ่านตาราง Addons
     แทน genv.__AutoXxx ปิดสคริปต์ที่เดียวปิดครบ รันซ้ำไม่ซ้อน
  2) config รวมไฟล์เดียว ForgeMineSell_config.json (หัวข้อ addons) ไฟล์เก่าของ addon ยังอ่านย้ายค่าให้ครั้งแรก
  3) แก้ Boss ล้ม/ไม่พร้อมแล้ว farm ยืนนิ่ง: รอบบอสล้มติดกัน failLimit ครั้ง = พักบอส (failPauseSec, ล้มซ้ำพักนานขึ้น)
     ระหว่างพัก farm ทำงานต่อ
  4) Boss บังคับเปิด parry ผ่าน setForced (ไม่เขียนทับค่าที่ผู้ใช้ตั้ง ไม่ติดไฟล์ถ้าปิดกลางบอส)
  5) parry สลับอาวุธ (equipWeapon) ไม่ถูก main แย่งหยิบพิกแอกซ์ระหว่างสลับ (Addons.toolSwapUntil)

  >>> เวอร์ชันก่อนหน้า (v0.3.0 -> v0.3.1) <<<
  1) Farm Monster: มอนชื่อต่างกันแค่เลขท้าย (a1 a2 a3 a4) รวมเป็นรายการเดียวชื่อ "a" (mobBaseName)
     ค่า monsters ที่เซฟไว้เป็นชื่อมีเลขท้าย จะถูกแปลงเป็นชื่อรวมให้ตอนโหลด
  2) Farm Monster: เพิ่มการ์ด "โซนที่จะตีมอน" ใช้ลิสต์โซนเดียวกับโหมดขุด (zoneNameList)
     ตีเฉพาะมอนที่อยู่ห่างหินของโซนนั้นไม่เกิน CFG.mobZoneRange (ผมไม่รู้ว่าเกมเก็บโซนของมอนไว้ตรงไหน
     เลยใช้ตำแหน่งหินของโซนแทน) ไม่เลือกโซนเลย = ทุกโซน

  >>> เวอร์ชันก่อนหน้า (v0.2.3 -> v0.3.0) <<<
  1) ขายแร่: เพิ่ม "เก็บแร่ไว้ชนิดละ N ชิ้น" (CFG.keepOre) แร่ใน rarity ที่เลือกจะขายเฉพาะส่วนที่เกิน N
     (0 = ขายหมดเหมือนเดิม) ถ้าอ่านจำนวนในกระเป๋าไม่ได้จะไม่ขายตัวนั้น กันขายเกิน
  2) โหลดรายชื่อแร่/หินจากหน้า Index เอง (autoLoadIndex) รอเมนูสร้างเสร็จแล้วกดแท็บให้ ไม่ต้องเปิด Index เอง
     และอ่านทุก Grid ถ้าชื่อเกาะไม่ตรงโซนที่รู้จัก
  3) กันยืนนิ่งค้าง: (ก) ตายแล้วเกิดใหม่ให้ลอยกลับไปหินเอง (ข) จุดคริหายไม่ต้องรอ 30 วิ
     (ค) remote ตี/ขาย มีเวลาหมด (ง) watchdog ไม่ขยับนานเกิน CFG.watchdogSeconds = ข้ามหินก้อนนั้น

  >>> เวอร์ชันก่อนหน้า (v0.2.2 -> v0.2.3) <<<
  1) หินที่ถูกข้ามเพราะแร่ไม่ตรง: จำ HP ตอนข้ามไว้ (markSkip) ถ้า HP เปลี่ยน/รี (skipExpired)
     จะกลับไปขุดก้อนนั้นใหม่ทันที ไม่ต้องรอครบ oreSkipSeconds
  2) findRock + mineRock: ทุกจุดที่ตั้ง skipped[] ของหินเปลี่ยนมาใช้ markSkip เพื่อเก็บ HP ด้วย
]]

-- กันรันซ้ำ / stop old copy
local genv = (getgenv and getgenv()) or _G
if genv.__ForgeMS then pcall(genv.__ForgeMS.stop) end
if genv.__ForgeLoading then pcall(genv.__ForgeLoading.cancel) end
local Boot = (function()
    local boot = { loading = true, cancelled = false, percent = 0, instances = {} }
    local gui, title, percentLabel, fill
    local sliceAt = os.clock()
    local function new(class, props, parent)
        local object = Instance.new(class)
        for key, value in pairs(props) do object[key] = value end
        if parent then object.Parent = parent end
        return object
    end
    local function attach()
        local function tryParent(parent)
            if parent and not gui.Parent then pcall(function() gui.Parent = parent end) end
        end
        if type(gethui) == "function" then local ok, parent = pcall(gethui); if ok then tryParent(parent) end end
        local ok, core = pcall(game.GetService, game, "CoreGui")
        if ok then tryParent(core) end
        local players = game:GetService("Players")
        local player = players.LocalPlayer
        if player then tryParent(player:FindFirstChildOfClass("PlayerGui")) end
    end
    local function createPopup()
        gui = new("ScreenGui", { Name = "ForgeScriptLoading", ResetOnSpawn = false, DisplayOrder = 1000000, ZIndexBehavior = Enum.ZIndexBehavior.Sibling })
        local card = new("Frame", { Size = UDim2.new(0.65, 0, 0, 180), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = Color3.fromRGB(18, 7, 9), BorderSizePixel = 0, ClipsDescendants = true }, gui)
        new("UISizeConstraint", { MinSize = Vector2.new(232, 180), MaxSize = Vector2.new(420, 180) }, card)
        new("UICorner", { CornerRadius = UDim.new(0, 14) }, card)
        new("UIStroke", { Color = Color3.fromRGB(64, 26, 30), Thickness = 1 }, card)
        new("TextLabel", { Size = UDim2.fromOffset(56, 56), Position = UDim2.new(0.5, 0, 0, 12), AnchorPoint = Vector2.new(0.5, 0), BackgroundTransparency = 1, Font = Enum.Font.GothamBold, Text = "G", TextSize = 48, TextColor3 = Color3.fromRGB(214, 48, 64) }, card)
        title = new("TextLabel", { Size = UDim2.new(1, -32, 0, 32), Position = UDim2.fromOffset(16, 76), BackgroundTransparency = 1, Font = Enum.Font.GothamMedium, Text = "", TextSize = 16, TextWrapped = true, TextColor3 = Color3.fromRGB(247, 235, 236) }, card)
        percentLabel = new("TextLabel", { Size = UDim2.new(1, -32, 0, 28), Position = UDim2.fromOffset(16, 112), BackgroundTransparency = 1, Font = Enum.Font.GothamBold, Text = tostring(boot.percent) .. "%", TextSize = 24, TextColor3 = Color3.fromRGB(247, 235, 236) }, card)
        local track = new("Frame", { Size = UDim2.new(1, -48, 0, 8), Position = UDim2.fromOffset(24, 156), BackgroundColor3 = Color3.fromRGB(36, 16, 19), BorderSizePixel = 0 }, card)
        new("UICorner", { CornerRadius = UDim.new(0, 4) }, track)
        fill = new("Frame", { Size = UDim2.fromScale(boot.percent / 100, 1), BackgroundColor3 = Color3.fromRGB(214, 48, 64), BorderSizePixel = 0 }, track)
        new("UICorner", { CornerRadius = UDim.new(0, 4) }, fill)
        boot.gui = gui
        attach()
    end
    function boot.checkpoint()
        if boot.cancelled then error("Loading cancelled", 0) end
        if not boot.loading then return end
        -- คืนเฟรมตามเวลาที่ใช้จริง ไม่เพิ่มเวลารอปลอม
        if os.clock() - sliceAt >= 0.008 then
            task.wait()
            sliceAt = os.clock()
            if boot.cancelled then error("Loading cancelled", 0) end
        end
    end
    function boot.advance(value)
        boot.checkpoint()
        if not boot.loading then return end
        value = math.clamp(math.floor(value), 0, 99)
        if value <= boot.percent then return end
        boot.percent = value
        percentLabel.Text = tostring(value) .. "%"
        fill.Size = UDim2.fromScale(value / 100, 1)
        attach()
        task.wait()
        sliceAt = os.clock()
        boot.checkpoint()
    end
    function boot.setTitle(text) title.Text = text end
    function boot.waitReady()
        while boot.loading and not boot.cancelled do task.wait() end
        return not boot.cancelled
    end
    function boot.cancel(skipRuntime)
        if not boot.loading and not gui and not boot.window then return end
        boot.cancelled, boot.loading = true, false
        local stop, window = boot.stopRuntime, boot.window
        boot.stopRuntime, boot.window = nil, nil
        if not skipRuntime and stop then pcall(stop) end
        if window and window.Unload then pcall(function() window:Unload() end) end
        for _, instance in ipairs(boot.instances) do pcall(function() instance:Destroy() end) end
        boot.instances = {}
        if gui then gui:Destroy(); gui = nil; boot.gui = nil end
    end
    function boot.fail(err)
        if boot.cancelled then return end
        boot.cancel()
        createPopup()
        title.Text = boot.failureTitle or tostring(err)
        warn("[ForgeMS][Load] " .. tostring(err))
    end
    function boot.finish()
        if boot.cancelled then return end
        boot.percent, boot.loading = 100, false
        percentLabel.Text = "100%"
        fill.Size = UDim2.fromScale(1, 1)
        if boot.interfaceGui then boot.interfaceGui.Enabled = true end
        boot.window, boot.stopRuntime = nil, nil
        boot.instances = {}
        task.wait()
        if gui then gui:Destroy(); gui = nil; boot.gui = nil end
    end
    createPopup()
    return boot
end)()
genv.__ForgeLoading = Boot

local function initializeScript()
-- Fn = ตารางเก็บฟังก์ชันหลัก เพราะ Luau ให้มี local ได้ไม่เกิน 200 ต่อฟังก์ชัน
-- เพิ่มฟังก์ชันใหม่ให้เขียนเป็น function Fn.ชื่อ() ห้ามใช้ local function ที่ระดับนี้
local Fn = {}
------------------------------------------------------------
-- 0) รอเกมโหลดครบก่อนรันสคริปต์ (กัน error ตอน UI/remote/ตัวละครยังไม่พร้อม)
--    ทุกขั้นมี timeout กันค้างถ้าบางอย่างไม่มา แก้ค่าเวลาได้ที่ LOAD_WAIT
--    Wait until the game is fully loaded before the script runs. Every step has a timeout so it never hangs.
------------------------------------------------------------
do
    local LOAD_WAIT = {
        character = 30, -- รอตัวละคร + HumanoidRootPart (วินาที)
        gui       = 30, -- รอ PlayerGui (วินาที)
        assets    = 20, -- รอ ContentProvider โหลด asset ที่ค้างคิวหมด (วินาที)
        knit      = 15, -- รอ Knit (ReplicatedStorage...Packages.Knit) โผล่ (วินาที)
        settle    = 1.0, -- ต้องนิ่งต่อเนื่องกี่วินาทีถึงนับว่าโหลดเสร็จ
    }
    local t0 = os.clock()
    local function waitUntil(cond, timeout)
        local deadline = os.clock() + timeout
        while os.clock() < deadline do
            local ok, res = pcall(cond)
            if ok and res then return true end
            task.wait(0.2)
        end
        return false
    end

    -- 1) เกมโหลดเสร็จ + ผู้เล่น
    if not game:IsLoaded() then game.Loaded:Wait() end
    local PlayersSvc = game:GetService("Players")
    while not PlayersSvc.LocalPlayer do task.wait(0.1) end
    local localPlr = PlayersSvc.LocalPlayer
    Boot.advance(5)

    -- 2) PlayerGui
    waitUntil(function() return localPlr:FindFirstChildOfClass("PlayerGui") ~= nil end, LOAD_WAIT.gui)
    Boot.advance(10)

    -- 3) ตัวละคร + HumanoidRootPart + Humanoid
    waitUntil(function()
        local ch = localPlr.Character
        return ch and ch:FindFirstChild("HumanoidRootPart") and ch:FindFirstChildOfClass("Humanoid")
    end, LOAD_WAIT.character)
    Boot.advance(15)

    -- 4) Knit โผล่ใน ReplicatedStorage (รองรับทั้งมี/ไม่มี Shared)
    waitUntil(function()
        local rs = game:GetService("ReplicatedStorage")
        local shared = rs:FindFirstChild("Shared")
        local pk = (shared and shared:FindFirstChild("Packages")) or rs:FindFirstChild("Packages")
        return pk and pk:FindFirstChild("Knit") ~= nil
    end, LOAD_WAIT.knit)
    Boot.advance(20)

    -- 5) asset ที่ค้างคิวโหลดหมด และนิ่งต่อเนื่อง LOAD_WAIT.settle วินาที
    local okCP, CP = pcall(game.GetService, game, "ContentProvider")
    if okCP and CP then
        local quietSince = nil
        waitUntil(function()
            if CP.RequestQueueSize == 0 then
                quietSince = quietSince or os.clock()
                return os.clock() - quietSince >= LOAD_WAIT.settle
            end
            quietSince = nil
            return false
        end, LOAD_WAIT.assets)
    end

    Boot.advance(25)
    print(("[ForgeMS] game ready (%.1fs) -> starting script"):format(os.clock() - t0))
end

local Players         = game:GetService("Players")
local RS              = game:GetService("ReplicatedStorage")
local RunService      = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local HttpService     = game:GetService("HttpService")
local lp              = Players.LocalPlayer

------------------------------------------------------------
-- 1) CONFIG
------------------------------------------------------------
local CFG = {
    lang         = "TH",
    tweenSpeed   = 55,
    mining       = false,
    autoSell     = false,
    sellEssence  = false, -- ขาย Essence ด้วยแท็บ Essence ในหน้า sell
    sellRune     = false, -- ขาย Rune ด้วยแท็บ Rune ในหน้า sell
    sellQuest    = false, -- ขายของในแท็บ Quest ของหน้า sell (ปิดไว้ก่อน กันขายของเควส)
    sellConsumables = false, -- ขายของในแท็บ Consumables ของหน้า sell (ปิดไว้ก่อน กันขายของใช้)
    sellInterval = 60,
    sellRarities = {}, -- rarity ที่จะขายผ่าน SellAnywhere (ว่าง = ไม่ขาย)
    mineLoadout  = 0, -- Loadout ที่ใช้ตอนขุดหิน (0 = ไม่ใช้, 1-6 = ช่อง Chips)
    mobLoadout   = 0, -- Loadout ที่ใช้ตอนตีมอน (0 = ไม่ใช้, 1-6 = ช่อง Chips)
    hitDelay     = 0.001,
    mineArg      = "Pickaxe",
    mode         = "mine", -- "mine" = ขุดหิน, "mob" = ตีมอน
    weaponArg    = "Weapon",
    attackSide   = "top", -- ด้านที่เข้าไปตี/ขุด: "top" ข้างบนหันลง / "side" ข้างๆ หันแนวนอน / "bottom" ข้างล่างหันขึ้น
    attackOffsetX = 0,    -- ระยะ offset studs แกน X จากตำแหน่งเป้า (มอน/หิน)
    attackOffsetY = 5,    -- ระยะ offset studs แกน Y
    attackOffsetZ = 0,    -- ระยะ offset studs แกน Z
    monsterTimeout = 30,
    monsterScanInterval = 1,
    monsterInterrupt = true, -- ขุดอยู่แล้วเจอมอนรอบๆ ให้หยุดขุดไปตีมอนก่อน
    monsterRange = 30,       -- ระยะรอบตัว (studs) ที่ถือว่าเจอมอน
    monsters = {},
    mobZoneRange = 80,       -- มอนต้องอยู่ห่างหินของโซนที่เลือกไม่เกินกี่ studs ถึงนับว่าอยู่ในโซน / max studs from a selected zone's rocks
    rockTimeout  = 20,
    stuckSeconds = 6,
    skipHPAbove  = 0,
    critDistance = 3,
    critHeight   = 0,
    hitCrit      = true,
    oreSkipSeconds = 300,
    ores = {},
    skipRocks = {}, -- หินที่ต้องเช็คแร่ (ชื่อตรงเป๊ะ) ไม่เลือกเลย = เช็คทุกก้อน
    scanInterval = 5,
    keepOre      = 0,    -- เก็บแร่แต่ละชนิดไว้กี่ชิ้น เกินนี้ขายทิ้ง 0 = ขายหมด / keep N of each ore, sell the rest, 0 = sell all
    sellTimeout  = 2,    -- รอ remote ขายสูงสุดกี่วิ / max seconds to wait for the sell remote
    hitTimeout   = 3,    -- รอ remote ตีสูงสุดกี่วิ กันเกมไม่ตอบแล้วยืนค้าง / max seconds to wait for a hit remote
    watchdogSeconds = 25, -- ไม่ขยับ/ไม่ตีโดนนานเกินนี้ = ข้ามหินก้อนนี้ / no progress this long = skip the rock
    areas = {},
    autoParry    = false,
    parryDelayMs = 120,
    autoComet    = false,
    cometDelayMs = 250,
    autoSantaGift = false,       -- Auto เก็บ Santa Gift (workspace.Debris.SantaGifts)
    santaGiftTimeout = 15,       -- ชนแล้วไม่หายภายในกี่วิ แล้วข้ามชิ้นนั้น (5-120)
    autoBoss     = false,
    bossName     = "Skeleton King",
    bossTier     = 1,
    bossCooldown = 600,
    bossTravelMode = "waypoint", -- วิธีไปหาบอส: "waypoint" วาร์ปอย่างเดียว / "tween" บินอย่างเดียว
    loaderUrl    = "",          -- ลิงก์ raw ของสคริปต์ ใช้รันต่อหลังย้ายเกาะ (queue_on_teleport)
    autoPotion   = false,
    potionIntervalMin = 3, -- กิน potion ทุกกี่นาที (1-5)
    potionBuyCount = 3,    -- ซื้อ potion เพิ่มกี่ชิ้นเมื่อหมด (1-10)
    autoForge    = false,
    forgeItemType = "Weapon", -- Weapon / Armor / Golem
    forgeOresPerCraft = 4,    -- จำนวนแร่ต่อการ forge 1 ครั้ง (3-10)
    forgePerfect = true,      -- เล่นมินิเกม Melt/Pour/Hammer เป๊ะ 100%
    forgeMelt    = true,
    forgePour    = true,
    forgeMold    = true,
    forgeHammer  = true,
    forgeAccept  = true,
    autoClaimCodex = false,
    autoClaimMail = false,
    autoClaimLevel = false,
    autoClaimMedal = false,
    autoClaimQuestBoard = false,
    claimInterval = 30,
    autoDungeon = false,
    dungeonIndex = 1,
    dungeonTier = 1,
    dungeonDelay = 10,
    dungeonStay = 45,
    autoRaid = false,
    autoAbyss = false,
    autoFrostbound = false,
    frostboundDifficulty = 2,    -- 1 = Normal, 2 = Hard
    frostboundPartySize = 1,     -- 1 - 4 คน (default 1)
    frostboundSleighRadius = 10,  -- ระยะเช็คมอนรอบจุดยืนรอ (1 - 10 studs)
    frostboundAutoRetry = true,   -- Frostbound: retry อัตโนมัติหลังบอสตาย (แยกจาก raidAutoRetry)
    noclip = false,              -- Noclip: เดินทะลุพื้น/กำแพง (เปิด/ปิดอิสระ ไม่ผูก Start Farm)
    raidAutoRetry = true,
    raidMode = "Raid",
    raidDelay = 10,
    raidMaxSec = 240,
    raidDiff = 1,       -- Eclipse Temple: ความยาก 1-5 (1=Normal .. 5=Hardcore)
    raidSize = 1,       -- Eclipse Temple: จำนวนคน 1-4
    abyssDiff = 1,      -- Tower Of Hell: ความยาก 1-15
    abyssSize = 1,      -- Tower Of Hell: จำนวนคน 1-4
    autoClaimDaily = false,
    autoClaimAltar = false,
    autoClaimGroup = false,
    autoClaimSeasonal = false,
    autoClaimSeasonalMinReady = 1, -- รอให้ปุ่ม Open พร้อมกันกี่อันค่อยกด (1-3)
    autoClaimSeasonalPoll = 2,     -- ตรวจหน้ากิจกรรมทุกกี่วิ (1-60)
    autoClaimReturning = false,
    autoExMastery = false,
    autoExCraft = false,
    autoExGuild = false,
    guildTravelTimeout = 8,
    guildBossTimeout = 8,
    waypointTimeout = 8,
    autoExEventChest = false,
    autoExAccessory = false,
    autoExEnhance = false,
    autoExEnhanceMinChance = 0.5,
    autoExRunes = false,
    autoExSeal = false,
    autoExRestartWarn = false,
    autoExInterval = 60,
    raidAutoRevive = true,
    raidAutoVote = true,
    raidSkipCutscene = true,
    raidAbyssPick = true,
    raidAbyssReroll = false,
    raidAbyssStopFloor = 0,
    raidAbyssHealPct = 50,
    autoMulti = false,
    multiAbyssMin = 10,
    multiDungeonMin = 10,
    autoRerollRace = false,       -- Auto Reroll Race: สุ่มเผ่าจนกว่าจะได้เผ่าที่เลือก
    raceTargets = {},             -- เผ่าที่ต้องการ (ว่าง = สุ่มไปเรื่อย ๆ)
    raceRerollArg = "Krampus",    -- argument ที่ 1 ของ RaceService.RF.Reroll (fallback; ปกติใช้เผ่าเป้าหมายจาก raceTargets; เกมส่ง "Krampus" ตอนไม่ได้เลือก)
    raceRerollDelay = 0.8,        -- รอหลัง reroll ก่อนเช็คผล/รอบถัดไป (วินาที)
    uiTheme = "Dark Red",
    uiOpacity = 0,
}

-- ระยะ offset studs XYZ จากตำแหน่งเป้า (ใช้ทั้งตีมอนและขุดหิน)
function Fn.attackOffsetVec()
    return Vector3.new(CFG.attackOffsetX or 0, CFG.attackOffsetY or 0, CFG.attackOffsetZ or 0)
end

-- เอียงตัวละครตามด้านที่ตี (องศา): top = -90 หันลง, bottom = +90 หันขึ้น, side = 0 หันแนวนอน
function Fn.attackPitchDeg()
    if CFG.attackSide == "top" then return -90 end
    if CFG.attackSide == "bottom" then return 90 end
    return 0
end

-- จุดยืน/จุดตีเทียบกับจุดกึ่งกลางเป้า (center) ตามด้านที่เลือก + offset studs XYZ
-- top = เหนือจุดกึ่งกลาง (Y เป็นบวก), bottom = ใต้จุดกึ่งกลาง (Y เป็นลบ), side = ข้างๆ แนวนอน
function Fn.attackStandPoint(center, curPos)
    local x = CFG.attackOffsetX or 0
    local y = CFG.attackOffsetY or 0
    local z = CFG.attackOffsetZ or 0
    local side = CFG.attackSide
    if side == "top" then
        return center + Vector3.new(x, math.abs(y), z)
    elseif side == "bottom" then
        return center + Vector3.new(x, -math.abs(y), z)
    end
    -- side: อยู่ข้างจุดกึ่งกลางแนวนอน ใช้ X/Z เป็นระยะข้าง ถ้า X/Z = 0 ใช้ |Y| เป็นระยะตามทิศจากศูนย์กลางมาทางตัวละคร
    local horiz = Vector3.new(x, 0, z)
    if horiz.Magnitude < 0.05 then
        local ref = (curPos or center) - center
        horiz = Vector3.new(ref.X, 0, ref.Z)
        if horiz.Magnitude < 0.05 then horiz = Vector3.new(1, 0, 0) end
        horiz = horiz.Unit * math.abs(y)
    end
    return center + horiz
end

------------------------------------------------------------
-- 2) ข้อความ TH / EN
------------------------------------------------------------
local TEXT = {
    TH = {
        title = "The Forge | ขุด + ขาย",
        hdrFilters = "ตัวกรอง", hdrSellTimer = "เวลาขายออโต้", hdrTargetingMove = "เป้าและการเคลื่อนที่", hdrForgeSteps = "ขั้นตอนการหลอม",
        loadoutName = "Loadout %d",
        start = "เริ่มขุด", stop = "หยุด",
        sellOn = "ขายออโต้: เปิด", sellOff = "ขายออโต้: ปิด",
        lang = "ภาษา: ไทย", speed = "ความเร็ว ",
        idle = "พร้อมแล้ว", loadingScript = "กำลังโหลดสคริปต์", scriptLoadFailed = "โหลดสคริปต์ไม่สำเร็จ",
        mining = "กำลังขุด: ",
        noTool = "ไม่เจอพิกแอกซ์ในมือ ถือไว้ก่อน",
        noRock = "ไม่เจอหิน รอสแกนใหม่...",
        zone = "โซน: ", zoneAll = "ทุกโซน", zones = "โซน",
        allZonesBtn = "ทุกโซน (ล้างที่เลือก)", refreshZones = "รีเฟรชรายชื่อโซน",
        mob = "มอน: ", mobAll = "ทุกมอน", kinds = "ชนิด",
        allMobsBtn = "ทุกมอน (ล้างที่เลือก)", refreshMobs = "รีเฟรชรายชื่อมอน",
        modeMine = "โหมด: ขุดหิน", modeMob = "โหมด: ตีมอน", startMob = "เริ่มตีมอน",
        noMob = "ไม่เจอมอน รอสแกนใหม่...", noWeapon = "ไม่เจอของในมือ ถืออาวุธไว้ก่อน",
        attacking = "กำลังตี: ",
        cardMode = "โหมดการทำงาน", cardModeDesc = "สลับระหว่างขุดหินกับตีมอน (ถ้ากำลังทำงานอยู่จะหยุดให้ก่อน)",
        valMine = "ขุดหิน", valMob = "ตีมอน",
        tabHome = "หน้าหลัก", tabMining = "ขุดแร่", tabForge = "หลอม", tabForgeGear = "หลอม & อุปกรณ์", tabCombat = "ต่อสู้", tabSelling = "ขายแร่", tabSetting = "ตั้งค่า", tabMisc = "อื่นๆ",
        tabRaid = "เรด & ดันเจี้ยน", tabDungeon = "ดันเจี้ยน",
        tabEvent = "อีเวนต์", tabPresents = "Presents", grpPresents = "ของขวัญ",
        tabTeleport = "Teleport", waypointTitle = "Waypoint Teleport",
        waypointDesc = "กดปุ่มเพื่อวาร์ป หยุด Farm และปล่อย hover ก่อนส่งคำขอ หากต้องการ Farm ต่อให้กด Start Farm อีกครั้ง",
        waypointAsura = "ไป Asura's Temple (Manual)", waypointTownHall = "ไป Town Hall (Manual)",
        waypointVillage = "ไป Village (Manual · เกาะ 2, 3)",
        waypointRuinedCave = "ไป RuinedCave (Manual · เกาะ 2)", waypointGoblinKing = "ไป Goblin King (Manual · เกาะ 2)",
        waypointFerry = "ไป Ferry (Manual · เกาะ 3)", waypointSpiderCave = "ไป Spider Cave (Manual · เกาะ 3)", waypointThePeak = "ไป The Peak (Manual · เกาะ 3)",
        waypointHolyTree = "ไป Holy Tree (Manual · เกาะ 4)", waypointBambooCave = "ไป Bamboo Cave (Manual · เกาะ 4)",
        waypointShogunIsland = "ไป Shogun's Island (Manual · เกาะ 4)", waypointRaids = "ไป Raids (Manual · เกาะ 4)",
        waypointIdle = "เลือกจุดหมายแล้วกดปุ่ม", waypointRequesting = "กำลังส่งคำขอวาร์ป...",
        waypointAccepted = "เซิร์ฟเวอร์รับคำขอวาร์ปแล้ว", waypointFailed = "วาร์ปด้วย Waypoint ไม่สำเร็จ",
        waypointMissing = "ไม่พบ remote RequestTeleport",
        islandTitle = "ย้ายเกาะ 1-4",
        islandDesc = "กดปุ่มเพื่อย้ายเกาะ ระบบจะวางประตูวาร์ปก่อนแล้วค่อยสั่งย้ายเกาะ",
        islandLoaderName = "ลิงก์สคริปต์ (ไว้รันต่อหลังย้ายเกาะ)",
        islandLoaderDesc = "ใส่ลิงก์ raw ของไฟล์สคริปต์ ใช้ตอนย้ายเกาะเพื่อให้สคริปต์รันต่อเองบนเกาะใหม่ ถ้าเว้นว่างไว้ต้องรันสคริปต์เองหลังย้าย",
        islandIdle = "เลือกเกาะแล้วกดปุ่ม", islandRequesting = "กำลังวางประตูวาร์ปและขอย้ายเกาะ...",
        islandAccepted = "ส่งคำขอย้ายเกาะแล้ว รอเกมย้ายเกาะ",
        islandAcceptedNoResume = "ส่งคำขอย้ายเกาะแล้ว (ไม่ได้ตั้งลิงก์สคริปต์ สคริปต์จะหยุดหลังย้ายเกาะ)",
        islandPortalMissing = "ไม่พบ remote ToolActivated (ใช้วางประตูวาร์ป)",
        islandPortalFailed = "วางประตูวาร์ปไม่สำเร็จ", islandMissing = "ไม่พบ remote TeleportToIsland",
        islandFailed = "ย้ายเกาะไม่สำเร็จ",
        islandBtn1 = "ไปเกาะ 1: Stonewake's Cross", islandBtn2 = "ไปเกาะ 2: Forgotten Kingdom",
        islandBtn3 = "ไปเกาะ 3: Frostspire Expanse", islandBtn4 = "ไปเกาะ 4: Crimson Sakura Isles",
        tabGuild = "กิลด์", cardGuildTravel = "ไปเกาะกิลด์ (Manual)",
        cardGuildTravelDesc = "กดปุ่มเพื่อไปหรือออกจากเกาะกิลด์ ไม่ต้อง Start Farm และไม่ลาออกจากกิลด์",
        cardGuildLeave = "ออกจากเกาะกิลด์ (Manual)", guildLeaveRequesting = "กำลังส่งคำขอออกจากเกาะกิลด์...",
        guildLeaving = "กำลังออกจากเกาะกิลด์...", guildLeaveFailed = "ออกจากเกาะกิลด์ไม่สำเร็จ",
        guildLeaveMissing = "ไม่พบ remote ออกจากเกาะกิลด์",
        guildTravelIdle = "พร้อมเดินทางไปเกาะกิลด์", guildTravelRequesting = "กำลังส่งคำขอไปเกาะกิลด์...",
        guildTraveling = "กำลังเดินทางไปเกาะกิลด์...", guildTravelFailed = "ไปเกาะกิลด์ไม่สำเร็จ",
        guildTravelMissing = "ไม่พบ remote ไปเกาะกิลด์",
        guildBossTitle = "สถานะ Guild Boss", guildBossRefresh = "รีเฟรชสถานะ Guild Boss",
        guildBossDesc = "อ่าน GetBossState เมื่อกดปุ่มเท่านั้น เวลาและรางวัลเป็นข้อมูล ณ ตอนรีเฟรช ไม่สั่งเรียกบอส",
        guildBossIdle = "กดรีเฟรชเพื่ออ่านสถานะบอส", guildBossLoading = "กำลังอ่านสถานะ Guild Boss...",
        guildBossFailed = "อ่านสถานะ Guild Boss ไม่สำเร็จ", guildBossMissing = "ไม่พบ remote GetBossState",
        guildBossYes = "ใช่", guildBossNo = "ไม่", guildBossUnknown = "—", guildBossSeconds = "%d วิ",
        guildBossSummary = "สถานะ: %s | Tier: %s\nHealth: %s | สมาชิกที่อยู่: %s\nเลเวลกิลด์: %s | GuildXP: %s\nCanSummon: %s | ชนะแล้ว: %s | รับหีบแล้ว: %s\nCountdown: %s | Reset: %s | Retry: %s\nPartyHealth (ค่าดิบ): %s\nRandomOres: Count %s, Amount %s",
        guildBossRewards = "รางวัล", guildBossBonus = "โบนัส", guildBossRewardLine = "%s x%s",
        guildBossChance = " (Chance: %s ตามค่าดิบ)",
        tabFrostbound = "Frostbound", cardFrostbound = "Auto Frostbound Workshop", cardFrostboundRetry = "Retry อัตโนมัติหลังบอสตาย",
        cardFrostboundRetryDesc = "ถ้าบอสใน Frostbound ตายหรือรอบจบ ให้เริ่มรอบใหม่ให้อัตโนมัติ",
        frostboundStatusDoors = "Auto Frostbound [3/4]: กำลังบินไปประตูใหญ่",
        frostboundStatusDoorWait = "Auto Frostbound [3/4]: รอประตูใหญ่โหลด...",
        cardNoclip = "Noclip (ทะลุกำแพง)", cardNoclipDesc = "ปิดการชนของตัวละคร เดินทะลุพื้น/กำแพงได้ เปิดค้างไว้จนกว่าจะปิดสวิตช์",
        tabRock = "Farm Rock", tabMonster = "มอนสเตอร์",
        tabRockDesc = "ขุดหินตามโซน/แร่ที่เลือก + ขายออโต้",
        tabMonsterDesc = "ตีมอนสเตอร์ใน Living ตามรายการที่เลือก",
        cardZone = "โซนที่จะขุด", cardZoneDesc = "เลือกได้หลายโซน ไม่เลือกเลย = ทุกโซน",
        cardMob = "มอนที่จะตี", cardMobDesc = "ชื่อซ้ำ/เลขท้ายต่างกัน (a1 a2 a3) รวมเป็นอันเดียว ไม่เลือก = ทุกตัว เลข = จำนวนที่เจอ",
        cardMobZone = "โซนที่จะตีมอน", cardMobZoneDesc = "ใช้ลิสต์โซนเดียวกับโหมดขุด ตีเฉพาะมอนที่อยู่ใกล้หินของโซนนั้น ไม่เลือก = ทุกโซน",
        cardSell = "ขายออโต้", cardSellDesc = "ขายแร่แบบเงียบผ่าน remote ขายของเกมตาม rarity ที่เลือกด้านล่าง ไม่เปิดหน้าขายในเกม ตัวที่ติด Fav จะไม่ถูกขาย",
        cardSellEssence = "ขาย Essence", cardSellEssenceDesc = "ขาย Essence ในแท็บ Essence ของหน้า sell ตาม rarity ที่เลือก",
        cardSellRune = "ขาย Rune", cardSellRuneDesc = "ขาย Rune ในแท็บ Rune ของหน้า sell ตาม rarity ที่เลือก",
        cardSellQuest = "ขาย Quest", cardSellQuestDesc = "ขายของในแท็บ Quest ของหน้า sell ตาม rarity ที่เลือก (ปิดไว้ก่อน กันขายของเควส)",
        cardSellConsumables = "ขาย Consumables", cardSellConsumablesDesc = "ขายของในแท็บ Consumables ของหน้า sell ตาม rarity ที่เลือก (ปิดไว้ก่อน กันขายของใช้)",
        cardMineLoadout = "Loadout ขุดแร่", cardMineLoadoutDesc = "สลับ Loadout อัตโนมัติก่อนขุดหิน 0 = ไม่ใช้, 1-6 = ช่องใน Loadouts > Chips",
        cardMobLoadout = "Loadout ตีมอน", cardMobLoadoutDesc = "สลับ Loadout อัตโนมัติก่อนตีมอน 0 = ไม่ใช้, 1-6 = ช่องใน Loadouts > Chips",
        loadoutNone = "ไม่ใช้ Loadout",
        cardRarity = "Rarity ที่จะขาย", cardRarityDesc = "เลือกได้หลาย rarity จากในเกม ไม่เลือกเลย = ไม่ขายแร่ ตัวที่ติด Fav ไม่ขายเสมอ",
        rarityNone = "ไม่ขาย (ยังไม่เลือก)", allRaritiesBtn = "ล้าง rarity ที่เลือก", refreshRarities = "รีเฟรชรายชื่อ rarity",
        searchPlaceholder = "ค้นหา...", searchNone = "ไม่พบรายการที่ตรงกับการค้นหา",
        cardSpeed = "ความเร็วบิน", cardSpeedDesc = "studs ต่อวินาที ปรับได้ 1-100 ยิ่งสูงยิ่งเสี่ยงโดนเตะ",
        cardLang = "ภาษา", cardLangDesc = "สลับภาษาของเมนู ไทย / English", valLang = "ไทย",
        cardOre = "แร่ที่ต้องการ", cardOreDesc = "ข้ามหินที่ไม่มีแร่ที่เลือก ไม่เลือกเลย = ขุดทุกหิน รายชื่อเพิ่มเองเมื่อสคริปต์เห็นแร่ใหม่",
        oreAll = "ทุกแร่", allOresBtn = "ทุกแร่ (ล้างที่เลือก)", refreshOres = "รีเฟรชรายชื่อแร่",
        cardSkip = "หินที่ต้องเช็คแร่", cardSkipDesc = "หินที่ติ๊ก: ตีจนแร่โผล่ ถ้าไม่ตรงค่อยข้าม ก้อนอื่นขุดปกติ ไม่ติ๊กเลย = เช็คทุกก้อน",
        skipNone = "เช็คทุกก้อน", allSkipBtn = "เช็คทุกก้อน (ล้างที่เลือก)", refreshSkip = "รีเฟรชรายชื่อหิน",
        cardCrit = "ตีติดคริ", cardCritDesc = "ไปยืนหน้าจุดคริ (RockCritical) ของหินแล้วหันเข้าหา ให้การขุดโดน part นั้น",
        cardAttackSide = "ด้านที่ตี / ขุด", cardAttackSideDesc = "ตำแหน่งเทียบกับจุดกึ่งกลางเป้า (หิน = pivot ของ model เช่น Medium Red Crystal, มอน = part ของมอน, บอส = part hitbox ของบอส) แล้วหันเข้าหาจุดกึ่งกลางเสมอ: ข้างบน = อยู่เหนือจุดกึ่งกลางหันลง / ข้าง = อยู่ข้างจุดกึ่งกลางหันแนวนอน / ข้างล่าง = อยู่ใต้จุดกึ่งกลางหันขึ้น",
        valSideTop = "ข้างบน", valSideSide = "ข้าง", valSideBottom = "ข้างล่าง",
        cardAttackOffset = "ระยะ offset studs (X/Y/Z)", cardAttackOffsetDesc = "ระยะ studs จากจุดกึ่งกลางเป้า (มอน/หิน/บอส) -50 ถึง 50: X = ซ้าย/ขวา, Y = บน/ล่าง (ข้างบนใช้ +Y, ข้างล่างใช้ -Y, ข้างใช้ X/Z เป็นระยะข้าง ถ้า X/Z = 0 ใช้ |Y| เป็นระยะข้าง), Z = หน้า/หลัง",
        cardAttackOffsetX = "offset X (studs)", cardAttackOffsetY = "offset Y (studs)", cardAttackOffsetZ = "offset Z (studs)",
        showUi = "เปิดเมนู (Ctrl)",
        selling = "กำลังขายแร่...", noSellItems = "ไม่มีแร่ตาม rarity ที่เลือก (ข้าม Fav)",
        sellUiMissing = "ไม่พบ remote SellAnywhere",
        sellUiKeepBlocked = "ขายผ่าน UI ไม่ได้ตอนตั้งเก็บแร่ไว้ และไม่พบ remote ขาย",
        sold = "ขายแล้ว",
        sellNextIn = "ขายรอบถัดไป: อีก %d วิ",
        sellNextOff = "ขายออโต้: ปิด",
        sellNextStopped = "ขายออโต้: รอ Start Farm",
        sellNextBusy = "ขายรอบถัดไป: รอแอดออนอื่นทำอยู่",
        sellLastOk = "รอบล่าสุด: ขายติด %d ชิ้น",
        sellLastFail = "รอบล่าสุด: ขายไม่ติด (%s)",
        sellLastNone = "รอบล่าสุด: ไม่มีของตาม rarity ที่เลือก",
        sellLastNever = "รอบล่าสุด: ยังไม่ได้ขาย",
        sellLastSelling = "รอบล่าสุด: กำลังขาย...",
        sellAgo = "เมื่อ %d วิที่แล้ว",
        sellError = "error",
        sellNowBtn = "ขายของตอนนี้ (Manual Test)",
        cardSellTimer = "รอบขายอัตโนมัติ (วินาที)", cardSellTimerDesc = "ตั้งเวลาวนลูปขายแร่อัตโนมัติ 1-180 วินาที (ค่าเริ่มต้น 60)",
        cardKeep = "เก็บแร่ไว้ชนิดละ", cardKeepDesc = "เก็บแร่แต่ละชนิดไว้กี่ชิ้น (ใน rarity ที่เลือก) เกินจากนี้ขายทิ้ง 0 = ขายหมด",
        unstuck = "ยืนค้างนานเกินไป ข้ามหินก้อนนี้", noRockSkipped = "หินที่เหลือถูกข้ามอยู่ รอหินรีเกิด...",
        cardParry = "Auto parry (ปุ่ม P)", cardParryDesc = "บล็อกอัตโนมัติเมื่อมอนเริ่มโจมตี ใช้ได้เมื่อถืออาวุธ (StartBlock)",
        cardParryDelay = "Parry timing (ms)", cardParryDelayDesc = "ดีเลย์แตะครั้งแรกหลังมอนเริ่มโจมตี 0-2000 (ค่าเริ่มต้น 120)",
        cardComet = "Auto comet (ปุ่ม C)", cardCometDesc = "ถ้ามี Comet Rock ในแผนที่ ให้บินไปขุดก่อนงานอื่น",
        cardCometDelay = "Comet hit delay (ms)", cardCometDelayDesc = "ระยะห่างระหว่างการตี comet 80-2000 (ค่าเริ่มต้น 250)",
        cardSanta = "Auto เก็บ Santa Gift", cardSantaDesc = "ถ้ามี Gift ใน workspace.Debris.SantaGifts ให้บินไปชน Box เพื่อเก็บก่อนงานอื่น",
        cardSantaTimeout = "Santa Gift timeout (วินาที)", cardSantaTimeoutDesc = "ชนแล้ว Gift ไม่หายภายในกี่วิ จะข้ามชิ้นนั้น 5-120 (ค่าเริ่มต้น 15)",
        santaStatusWait = "รอ Santa Gift", santaStatusFound = "เจอ Santa Gift — บินไปเก็บก่อน", santaStatusSkip = "ข้าม Santa Gift ที่ค้าง", santaStatusOff = "ปิด / off",
        cardPotion = "Auto potion", cardPotionDesc = "กิน LuckPotion2 + MinerPotion2 ตามinterval ถ้าหมดจะบินไปซื้อที่ร้านแล้วกลับมาฟาร์มต่อ",
        cardPotionInterval = "Potion interval (นาที)", cardPotionIntervalDesc = "กิน potion ทุกกี่นาที 1-5 (ค่าเริ่มต้น 3)",
        cardPotionBuy = "Potion buy amount", cardPotionBuyDesc = "จำนวน potion ที่ซื้อเพิ่มต่อครั้งเมื่อหมด 1-10 (ค่าเริ่มต้น 3)",
        cardForge = "Auto forge (100% Masterwork)", cardForgeDesc = "บินไปเตา forge เปิดหน้า forge เลือกแร่ใน Stash แล้ว forge อัตโนมัติ เล่นมินิเกม Melt/Pour/Hammer ให้เป๊ะ 100% ทุบแม่พิมพ์เอง แล้วกด Accept วนซ้ำจนกว่าแร่จะหมด",
        cardForgeType = "ประเภทที่ forge", cardForgeTypeDesc = "เลือก Weapon (อาวุธ) Armor (เกราะ) หรือ Golem (โกเลม ใช้แร่ 10 ชิ้น แร่ rarity สูงสุดก่อน)",
        cardForgeOres = "จำนวนแร่ต่อครั้ง", cardForgeOresDesc = "ใช้แร่กี่ชิ้นต่อการ forge 1 ครั้ง 3-10 (ค่าเริ่มต้น 4) ดึงจาก Stash อัตโนมัติ (Golem ใช้ 10 ชิ้นเสมอ)",
        cardForgePerfect = "Perfect 100% (Masterwork)", cardForgePerfectDesc = "เล่นมินิเกม Melt/Pour/Hammer อัตโนมัติแบบเป๊ะ 100%",
        cardForgeSelectOres = "เลือกแร่ที่ใช้ Forge", cardForgeSelectOresDesc = "เลือกแร่ที่ต้องการใช้ forge (เลือกได้หลายชนิด) ไม่เลือกเลย = ใช้แร่อัตโนมัติจาก Stash",
        cardForgeMelt = "Auto Melt", cardForgeMeltDesc = "เล่นมินิเกมหลอมแร่ (Melt) อัตโนมัติ",
        cardForgePour = "Auto Pour", cardForgePourDesc = "เล่นมินิเกมเทแร่ (Pour) อัตโนมัติ",
        cardForgeMold = "Auto Mold", cardForgeMoldDesc = "คลิกทุบแม่พิมพ์ (Debris.Mold) อัตโนมัติ",
        cardForgeHammer = "Auto Hammer", cardForgeHammerDesc = "ตีดาบ/กดโน้ต Hammer (HammerMinigame & SwordGlow) อัตโนมัติ",
        cardForgeAccept = "Auto Accept", cardForgeAcceptDesc = "กดปุ่ม Accept หลัง Forge เสร็จอัตโนมัติ",
        cardBoss = "Auto boss (ปุ่ม B)", cardBossDesc = "ต้องกด Start Farm: Auto Boss จะวนทำบอสที่เลือกไว้ทีละตัว (ต้องใส่ลิงก์สคริปต์ก่อน) ย้ายเกาะให้เอง วาร์ปไปจุดบอส สร้างห้อง เลือกระดับ กดยืนยัน และตีบอส หยุดรอเมื่อมี Comet",
        cardBossTarget = "บอสที่จะทำ (เลือกได้หลายตัว)", cardBossTargetDesc = "เลือกได้หลายบอส ระบบจะวนตามลำดับ Skeleton King → Golem → Asura's Incarnate และย้ายเกาะให้เอง แต่ละบอสมี cooldown แยกกัน ปิด Auto Boss และรอรอบเดิมจบก่อนเปลี่ยนรายการ",
        bossTargetSkeleton = "Skeleton King (เกาะ 2)", bossTargetGolem = "Golem (เกาะ 3)", bossTargetAsura = "Asura's Incarnate (เกาะ 4)",
        bossTargetBusy = "ปิด Auto Boss และรอรอบปัจจุบันจบก่อนเปลี่ยนบอส",
        cardBossTravel = "วิธีไปหาบอส", cardBossTravelDesc = "เลือกวิธีที่ใช้ทุกครั้ง: Waypoint = วาร์ปไปจุดใกล้บอสก่อน แล้วบินต่อช่วงสั้นๆ ไปหน้าประตูสร้างห้อง / Tween = บินตรงไปหน้าประตูสร้างห้องอย่างเดียว ไม่วาร์ป",
        bossTravelWaypoint = "Waypoint (วาร์ปแล้วบินต่อ)", bossTravelTween = "Tween (บินตรงอย่างเดียว)",
        bossWaypointMissing = "Auto Boss: ไม่พบ remote RequestTeleport สำหรับวาร์ป waypoint",
        bossWaypointFailFmt = "Auto Boss: วาร์ปไป %s ไม่สำเร็จ: %s",
        cardBossTier = "Boss tier (1-4)", cardBossTierDesc = "ค่า Tier แยกตามบอส (1-4): Skeleton King เริ่ม 1, Golem เริ่ม 1, Asura เริ่ม 3",
        cardBossTierSkeleton = "Tier Skeleton King (1-4)", cardBossTierGolem = "Tier Golem (1-4)", cardBossTierAsura = "Tier Asura's Incarnate (1-4)",
        cardBossCd = "Boss cooldown wait (s)", cardBossCdDesc = "ตั้งรอบ cooldown ใช้กติกาเดียวกันทั้ง 3 บอส 600-3600 วิ แต่ละบอสนับเวลาของตัวเองแยกกัน",
        bossReady = "พร้อม",
        bossCooldownFmt = "ติด cooldown รอถึง %s (%d วิ)",
        bossCooldownBossFmt = "%s ติด cooldown รอถึง %s (%d วิ)",
        bossDeadWait = "ตัวละครตาย รอเกิด", bossFightTimeout = "ครบเวลาต่อสู้ จบรอบ", bossGone = "บอสหายแล้ว จบรอบ",
        bossMiningShield = "ขุดเสาโล่บอส", bossAttack = "ตีบอส", bossNoWeapon = "ไม่มีอาวุธในกระเป๋า",
        bossFailPauseFmt = "บอสตัวนี้ล้มติดกัน พักไว้ %d วิ แล้วไปต่อบอสตัวอื่นหรือ farm",
        bossIslandWait = "Auto Boss: รอโหลดเกาะ...", bossTravelIslandFmt = "Auto Boss: กำลังย้ายไปเกาะ %d",
        bossTravelFailed = "Auto Boss: ย้ายเกาะไม่สำเร็จ",
        bossTravelNoApi = "Auto Boss: executor นี้ไม่มี queue_on_teleport ย้ายเกาะแล้วรันต่อไม่ได้",
        bossTravelNoQueue = "Auto Boss: ต้องใส่ลิงก์สคริปต์ก่อน ถึงจะย้ายเกาะแล้วรันต่อได้",
        bossTeleporting = "Auto Boss: ส่งคำขอย้ายเกาะแล้ว รอเกาะใหม่",
        bossWaypointFmt = "Auto Boss: กำลังวาร์ปไป %s",
        bossGateMissing = "Auto Boss: ไม่เจอจุดสร้างห้องบอส", bossFly = "Auto Boss: บินไปจุดสร้างห้องบอส",
        bossFlyFailed = "Auto Boss: บินไปจุดสร้างห้องบอสไม่สำเร็จ",
        bossCreatePartyFmt = "สร้างปาร์ตี้ %s", bossCreatePartyFailFmt = "CreateParty ล้มเหลว: %s",
        bossSetTierFmt = "เลือกระดับ %d", bossSetTierFailFmt = "SetTier ล้มเหลว: %s",
        bossArenaLoadingFmt = "เกมกำลังเข้า arena (%s)", bossActivating = "ยืนยันสร้างห้อง รอวาร์ป",
        bossActivateFailFmt = "Activate ล้มเหลว: %s", bossNoBossInRoom = "ไม่เจอบอสในห้อง รอรอบหน้า",
        bossWaitRespawn = "รอตัวละครเกิด", bossNoPartyRemote = "ไม่พบ PartyService remote",
        bossInRoom = "เข้าห้องบอสแล้ว", bossErrorFmt = "error: %s",
        grpCombat = "ต่อสู้: Parry / Comet",
        grpBoss = "บอสออโต้",
        grpPotion = "โพชั่นออโต้",
        grpForge = "ฟอร์จออโต้",
        grpClaim = "Auto claim รางวัล",
        cardClaimCodex = "Auto claim Codex", cardClaimCodexDesc = "เรียก CodexService.RF.ClaimAll เพื่อรับรางวัลสมุดสะสมที่ยังไม่รับ ทำงานทันทีที่เปิด toggle",
        cardClaimMail = "Auto claim Mail", cardClaimMailDesc = "อ่าน GetMailbox แล้ว Claim ทีละฉบับเฉพาะเมลที่รับได้ ยังไม่รับ และไม่หมดอายุ ไม่ต้องเปิดหน้าต่าง Mailbox",
        cardClaimLevel = "Auto claim Level Rewards", cardClaimLevelDesc = "เรียก LevelRewardsService.RF.ClaimAll เพื่อรับรางวัลเลเวล",
        cardClaimMedal = "Auto claim Medal Quest", cardClaimMedalDesc = "เรียก MedalQuestService.RF.Check แล้ว Claim เพื่อรับรางวัลเหรียญ",
        cardClaimQuestBoard = "Auto claim Quest Board", cardClaimQuestBoardDesc = "เรียก QuestBoardService.RF.ClaimQuest และ ClaimChest เพื่อรับรางวัลกระดานเควส",
        cardClaimInterval = "Claim interval (วินาที)", cardClaimIntervalDesc = "ตรวจรับรางวัลทุกกี่วินาที 5-600 (ค่าเริ่มต้น 30)",
        grpDungeon = "Auto Dungeon",
        cardDungeon = "Auto dungeon",
        cardDungeonDesc = "เข้า dungeon อัตโนมัติ: กดการ์ด EventPage.DungeonView, เรียก ChooseTier, จับคู่ด้วย MatchmakingService (Search/GetState/Respond), เรียก DungeonService.Enter และกด ProximityPrompt DungeonReturn/DungeonSealed พร้อม log [AutoDungeon]",
        cardDungeonIndex = "Dungeon number (1-2)", cardDungeonIndexDesc = "เลือกปุ่ม Dungeon_1 หรือ Dungeon_2 ใน EventPage.DungeonView",
        cardDungeonTier = "Dungeon tier (1-10)", cardDungeonTierDesc = "ค่า argument ที่ส่งให้ DungeonService.RF.ChooseTier",
        cardDungeonDelay = "Dungeon retry interval (วินาที)", cardDungeonDelayDesc = "ลองเข้า dungeon ใหม่ทุกกี่วินาที 3-120 (ค่าเริ่มต้น 10)",
        cardDungeonStay = "Dungeon stay time (วินาที)", cardDungeonStayDesc = "อยู่ข้างในกี่วินาทีก่อนกด ProximityPrompt DungeonReturn 5-600 (ค่าเริ่มต้น 45)",
        grpRaid = "Auto Raid / Abyss (Boss)",
        cardAbyss = "Auto Abyss",
        cardAbyssDesc = "เข้า Abyss อัตโนมัติ เปิด/ปิดแยกจาก Start Farm และ Raid",
        cardRaid = "Auto raid",
        cardRaidDesc = "เข้า Raid (Eclipse Temple) หรือ Abyss (Tower Of Hell) อัตโนมัติ: สร้างห้องด้วย MatchmakingService.RF.Search(name, diff, size, 0) แล้วรอวาร์ปเข้า arena, ตีมอน/บอสจาก markers (PlayerSpawn/Markers/*/MobSpawn/AbyssSpawns/BossSpawn), รับ Revive/Vote/Card, ข้าม cutscene และออกเมื่อจบรอบ พร้อม log [AutoRaid] (ถ้า Search ไม่ผ่านจะ fallback ไปกด ProximityPrompt เดิม)",
        cardRaidMode = "โหมด Raid / Abyss",
        cardRaidModeDesc = "Raid = workspace.RaidLevels (Eclipse Temple) หรือ OldRaidLevel, Abyss = workspace.AbyssArenas (Tower/Goblin/Island4/Island3)",
        valRaid = "Raid (Tower of Hell)", valAbyss = "Abyss (AbyssArenas)",
        cardRaidDelay = "Raid retry interval (วินาที)", cardRaidDelayDesc = "ลองเข้า raid/abyss ใหม่ทุกกี่วินาที 3-120 (ค่าเริ่มต้น 10)",
        cardRaidMax = "Raid max time (วินาที)", cardRaidMaxDesc = "อยู่ข้างใน arena ได้นานสุดกี่วินาทีก่อนออก 30-1800 (ค่าเริ่มต้น 240)",
        cardRaidDiff = "Raid difficulty (1-5)", cardRaidDiffDesc = "ความยากของ Eclipse Temple ที่ส่งใน Search: 1 Normal, 2 Epic, 3 Legendary, 4 Mythic, 5 Hardcore",
        cardRaidSize = "Raid party size (1-4)", cardRaidSizeDesc = "จำนวนคนที่ส่งใน Search ของ Eclipse Temple (1-4)",
        cardAbyssDiff = "Abyss difficulty (1-15)", cardAbyssDiffDesc = "ความยากของ Tower Of Hell ที่ส่งใน Search (1-15)",
        cardAbyssSize = "Abyss party size (1-4)", cardAbyssSizeDesc = "จำนวนคนที่ส่งใน Search ของ Tower Of Hell (1-4)",
        cardClaimDaily = "Auto claim Daily Login", cardClaimDailyDesc = "เรียก DailyLoginService.RF.Claim เพื่อรับรางวัลล็อกอินรายวัน",
        cardClaimAltar = "Auto claim Twilight Altar", cardClaimAltarDesc = "เรียก TwilightAltarService.RF.Offer แล้ว ClaimDaily เพื่อรับรางวัลแท่นบูชา",
        cardClaimGroup = "Auto claim Group Reward", cardClaimGroupDesc = "เรียก GroupRewardService.RF.Check แล้ว Claim เพื่อรับรางวัลกลุ่ม",
        cardClaimSeasonal = "Auto Collect Present (Event UI)", cardClaimSeasonalDesc = "กด Open1-3 เมื่อเกมแสดงปุ่มพร้อมรับ ตรวจตามความถี่ที่ตั้งไว้ด้านล่าง ไม่ต้อง Start Farm และไม่บินเก็บ Santa Gift",
        cardClaimSeasonalMinReady = "รอให้เก็บพร้อมกัน (1-3)", cardClaimSeasonalMinReadyDesc = "กดเฉพาะเมื่อปุ่มพร้อมรับครบตามจำนวนที่ตั้ง (1=มีอันเดียวก็กด, 3=รอครบ 3 พร้อมกัน) ถ้ายังไม่ครบจะรอตรวจถัดไป และต้องเปิดหน้ากิจกรรมค้างไว้",
        cardClaimSeasonalPoll = "ความถี่ตรวจหน้ากิจกรรม (วิ, 1-60)", cardClaimSeasonalPollDesc = "ตั้งแยกสำหรับ Present เท่านั้น ค่าเริ่มต้น 2 วิ (เดิมใช้ Claim interval 30 วิจึงเก็บช้า) ไม่เปลี่ยนรอบของ Mail/Codex/อื่น ๆ",
        cardClaimReturning = "Auto claim Returning Event", cardClaimReturningDesc = "เรียก ReturningEventService.RF.ClaimQuest และ ClaimTier เพื่อรับรางวัลอีเวนต์กลับมา",
        grpExtras = "Auto เพิ่มเติม (ฟรี/ปลอดภัย)",
        cardExMastery = "Auto Mastery (Claim + UseDouble)", cardExMasteryDesc = "เรียก MasteryService.RF.Claim และ UseDouble เพื่อรับรางวัลและใช้โบนัส Mastery",
        cardExCraft = "Auto Craft (เช็คของเสร็จ)", cardExCraftDesc = "เรียก OreCraftService.RF.CheckCraftCompletions เพื่อรับของที่คราฟต์เสร็จ",
        cardExGuild = "Auto Guild (รับคำขอ/คำเชิญ/บัฟ)", cardExGuildDesc = "เรียก GuildService.RF.HandleRequest, AnswerInvite(true), ActivateBuff (ไม่แตะ Donate/Kick/Leave/Disband)",
        cardExEventChest = "Auto Event Chest", cardExEventChestDesc = "เรียก SignatureEventService.RF.GetChests แล้ว ClaimChest ของที่ยังไม่เปิด",
        cardExAccessory = "Auto Accessory Chest", cardExAccessoryDesc = "เรียก AccessoryService.RF.OpenChest (สำรอง UseChest) เพื่อเปิดหีบเครื่องประดับ",
        cardExEnhance = "Auto Enhance (ตาม chance ขั้นต่ำ)", cardExEnhanceDesc = "เรียก EnhanceService.RF.GetUpgradeRequirements แล้ว EnhanceEquipment เฉพาะชิ้นที่ CalculateSuccessChance ถึง 50% (อ่านจาก API ก่อน ไม่มีข้อมูล = ไม่ทำ)",
        cardExRestartWarn = "Auto แจ้งเตือน Server Restart", cardExRestartWarnDesc = "เรียก ServerRestartService.RF.Active เพื่อเช็คและ log/แจ้งเตือนก่อนเซิร์ฟเวอร์รีสตาร์ท (ไม่ reconnect เอง)",
        cardExInterval = "Extras interval (วินาที)", cardExIntervalDesc = "ตรวจ Auto เพิ่มเติมทุกกี่วินาที 15-600 (ค่าเริ่มต้น 60)",
        cardExScan = "สแกน Remote ในแผนที่นี้", cardExScanDesc = "ดูรายชื่อ remote (ช่องที่สคริปต์ใช้ส่งคำสั่งหาเกม) ที่มองเห็นในแผนที่นี้ แค่ดูอย่างเดียว ไม่ส่งคำสั่งให้เกม และเห็นแค่ชื่อ ไม่เห็นค่าที่ส่ง",
        cardExScanNow = "สแกนเดี๋ยวนี้", cardExScanCopy = "คัดลอกผลสแกน",
        scanIdle = "กดสแกนเพื่อดูรายชื่อ remote ในแผนที่นี้", scanFound = "สแกนเสร็จแล้ว ดูรายละเอียดใน console ด้านล่าง หรือกดคัดลอกผล",
        scanFailed = "อ่านรายชื่อ remote ไม่สำเร็จ ลองกดสแกนใหม่อีกครั้ง",
        scanCopyDone = "คัดลอกผลสแกนแล้ว เอาไปวางในแชทได้เลย", scanCopyEmpty = "ยังไม่ได้สแกน กดสแกนเดี๋ยวก่อนแล้วค่อยคัดลอก",
        scanCopyNoApi = "คัดลอกอัตโนมัติไม่ได้ในเครื่องนี้ ให้ถ่ายหน้าจอ console แทน",
        scanRepHead = "พบ remote ทั้งหมด %d ตัว (Knit %d / อื่นๆ %d)", scanRepKnit = "Knit:", scanRepOther = "อื่นๆ (ไม่ใช่ Knit):",
        cardExCheck = "ตรวจแผนที่ตอนเปิดสคริปต์", cardExCheckDesc = "ตอนเปิดสคริปต์จะเช็คให้ว่าของสำคัญในแผนที่นี้ยังอยู่ครบไหม (remote จุดวาร์ป จุดสร้างห้องบอส) ถ้าขาดจะบอกว่ากระทบฟีเจอร์ไหน แค่ดู ไม่ปิดหรือแก้อะไรเอง",
        checkRunning = "กำลังตรวจของสำคัญในแผนที่...", checkFailed = "ตรวจแผนที่ไม่สำเร็จ (ดูรายละเอียดใน console)",
        checkAllOk = "ผลตรวจแผนที่: ครบทุกอย่าง ฟีเจอร์หลักใช้ได้ตามปกติ",
        checkMissingHead = "ผลตรวจแผนที่: ขาด %d อย่าง ฟีเจอร์ที่ใช้ของนั้นจะใช้ไม่ได้ ตัวอื่นยังใช้ได้",
        checkLine = "• ไม่พบ %s — ใช้กับ: %s",
        checkFeatIsland = "ย้ายเกาะ 1-4", checkFeatWaypoint = "วาร์ป Waypoint (ปุ่มใน Misc > Teleport / Auto Boss)",
        checkFeatBoss = "Auto Boss", checkFeatMining = "ขุดหิน (ดูโซนกับเกาะปัจจุบัน)",
        checkFeatRaid = "Auto Raid (โหมด Raid)", checkFeatRaidAbyss = "Auto Raid (โหมด Abyss)",
        cardRaidRevive = "Revive อัตโนมัติเมื่อล้ม", cardRaidReviveDesc = "กด Revive เมื่อได้รับ ReviveOffer (RaidService.Revive)",
        cardRaidVote = "โหวตอัตโนมัติ", cardRaidVoteDesc = "เรียก RaidService.GetVotes แล้ว Vote ตัวเลือกแรกเมื่อ VoteUpdated",
        cardRaidSkipCutscene = "ข้าม Cutscene อัตโนมัติ", cardRaidSkipCutsceneDesc = "เรียก RaidService.SkipCutscene ตอนเข้า Raid และตอน RaidRestarted",
        cardRaidLeave = "ออกจาก Raid / Abyss ตอนนี้", cardRaidLeaveDesc = "เรียก GoToIsland (Raid) หรือ AbyssService.Leave (Abyss) ทันที",
        cardAbyssPick = "เลือกการ์ดอัตโนมัติ", cardAbyssPickDesc = "เรียก AbyssService.PickCard(1) เมื่อมี CardOffer",
        cardAbyssReroll = "Reroll การ์ดก่อนเลือก", cardAbyssRerollDesc = "เรียก AbyssService.RerollCards ก่อน PickCard(1) (best-effort ดู log [AutoRaid])",
        cardAbyssStopFloor = "หยุด/ออกที่ชั้น (0 = ไม่จำกัด)", cardAbyssStopFloorDesc = "เช็ค AbyssService.GetInfo ทุก 5 วิ ถ้าถึงชั้นที่ตั้งจะออกจาก Abyss",
        cardAbyssHealPct = "เก็บ Heal Orb เมื่อ HP ต่ำกว่า (%)", cardAbyssHealPctDesc = "บินไปกิน HealOrb ใน Abyss เมื่อ HP ต่ำกว่าเปอร์เซ็นต์นี้ 10-95",
        cardAbyssLeave = "ออกจาก Abyss ตอนนี้", cardAbyssLeaveDesc = "เรียก AbyssReturn prompt หรือ AbyssService.Leave ทันที",
        cardDungeonLeave = "ออกจาก Dungeon ตอนนี้", cardDungeonLeaveDesc = "กด ProximityPrompt DungeonReturn หรือ DungeonSealed ทันที",
        cardCraftNow = "เช็ค/รับของที่คราฟต์เสร็จเลย", cardCraftNowDesc = "เรียก OreCraftService.CheckCraftCompletions ทันที",
        cardExRunes = "Auto ใส่ Rune ที่ดีที่สุด", cardExRunesDesc = "เรียก RunesmithService.GetState และ RuneService.GetPriceInfo แล้วลอง RuneService.PurchaseAttach (best-effort ดู log [AutoExtras])",
        cardRunesNow = "สแกน Rune ตอนนี้", cardRunesNowDesc = "เรียก RunesmithService.GetState วันนี้และ log ข้อมูล rune",
        cardExEnhanceMin = "โอกาสสำเร็จขั้นต่ำ (%)", cardExEnhanceMinDesc = "ไม่ Enhance ถ้า CalculateSuccessChance ต่ำกว่านี้ 5-100 (ค่าเริ่มต้น 50)",
        cardExSeal = "ใช้ FailStack Seal อัตโนมัติ", cardExSealDesc = "เรียก EnhanceService.SealFailStack เมื่อ chance ต่ำกว่า 100% ก่อน Enhance",
        cardEnhanceNow = "Enhance ทันที 1 รอบ", cardEnhanceNowDesc = "รัน Auto Enhance หนึ่งรอบทันที",
        cardMulti = "Auto สลับ Abyss ↔ Dungeon", cardMultiDesc = "เปิด/ปิดโหมด Abyss และ Dungeon สลับกันตามเวลาที่ตั้ง (ดู log [AutoMulti])",
        cardMultiAbyssMin = "เวลา Abyss (นาที)", cardMultiAbyssMinDesc = "เล่น Abyss กี่นาทีก่อนสลับไป Dungeon 1-180",
        cardMultiDungeonMin = "เวลา Dungeon (นาที)", cardMultiDungeonMinDesc = "เล่น Dungeon กี่นาทีก่อนสลับไป Abyss 1-180",
        cardUiTheme = "ธีมหน้าจอ", cardUiThemeDesc = "เปลี่ยนชุดสีของหน้าต่างทันที (Dark Red / Aether / Light / Midnight / Emerald / Sakura)",
        cardUiOpacity = "ความโปร่งใสหน้าต่าง (%)", cardUiOpacityDesc = "0 = ทึบ, 80 = โปร่งสุด (เห็นเกมด้านหลังได้)",
        grpRace = "Auto Reroll Race",
        cardRaceReroll = "Auto Reroll Race", cardRaceRerollDesc = "เรียก RaceService.RF.Reroll(currentRace, เผ่าเป้าหมาย) ซ้ำ ๆ จนกว่าจะได้เผ่าที่เลือก (อ่านผลจากค่าที่ remote คืนมา)",
        cardRaceTargets = "เผ่าที่ต้องการ", cardRaceTargetsDesc = "เลือกเผ่าที่จะหยุดสุ่มเมื่อได้ (ไม่เลือก = สุ่มไปเรื่อย ๆ จนกดปิด)",
        raceNone = "ยังไม่เลือก (สุ่มไปเรื่อย ๆ)", refreshRaces = "รีเฟรชรายชื่อเผ่า",
        cardRaceNow = "สุ่มเผ่า 1 ครั้ง (Manual)", cardRaceNowDesc = "เรียก Reroll หนึ่งครั้งแล้ว log ผลที่ได้",
        raceStatusRolling = "Race: สุ่มได้ %s ...", raceStatusGot = "Race: ได้ %s ตามเป้าแล้ว (หยุด)",
        raceStatusError = "Race: error %s",
    },
    EN = {
        title = "The Forge | Mine + Sell",
        hdrFilters = "FILTERS", hdrSellTimer = "SELL TIMER", hdrTargetingMove = "TARGETING & MOVE", hdrForgeSteps = "FORGE STEPS",
        loadoutName = "Loadout %d",
        start = "Start mining", stop = "Stop",
        sellOn = "Auto sell: ON", sellOff = "Auto sell: OFF",
        lang = "Language: EN", speed = "Speed ",
        idle = "Ready", loadingScript = "Loading script", scriptLoadFailed = "Script loading failed",
        mining = "Mining: ",
        noTool = "No pickaxe in hand, equip it first",
        noRock = "No rock found, rescanning...",
        zone = "Zone: ", zoneAll = "All zones", zones = "zones",
        allZonesBtn = "All zones (clear selection)", refreshZones = "Refresh zone list",
        mob = "Mob: ", mobAll = "All mobs", kinds = "types",
        allMobsBtn = "All mobs (clear selection)", refreshMobs = "Refresh mob list",
        modeMine = "Mode: Mine rocks", modeMob = "Mode: Hit mobs", startMob = "Start hitting mobs",
        noMob = "No monster found, rescanning...", noWeapon = "Nothing in hand, equip your weapon first",
        attacking = "Hitting: ",
        cardMode = "Mode", cardModeDesc = "Switch between mining rocks and hitting mobs (stops the current job first)",
        valMine = "Mine rocks", valMob = "Hit mobs",
        tabHome = "Home", tabMining = "Mine", tabForge = "Forge", tabForgeGear = "Forge & Gear", tabCombat = "Combat", tabSelling = "Sell", tabSetting = "Setting", tabMisc = "Misc",
        tabRaid = "Raid & Dungeon", tabDungeon = "Dungeon",
        tabEvent = "Event", tabPresents = "Presents", grpPresents = "Presents",
        tabTeleport = "Teleport", waypointTitle = "Waypoint Teleport",
        waypointDesc = "Press a button to teleport. Stops Farm and releases hover before requesting. Press Start Farm again to resume farming.",
        waypointAsura = "Asura's Temple (Manual)", waypointTownHall = "Town Hall (Manual)",
        waypointVillage = "Village (Manual · Island 2, 3)",
        waypointRuinedCave = "RuinedCave (Manual · Island 2)", waypointGoblinKing = "Goblin King (Manual · Island 2)",
        waypointFerry = "Ferry (Manual · Island 3)", waypointSpiderCave = "Spider Cave (Manual · Island 3)", waypointThePeak = "The Peak (Manual · Island 3)",
        waypointHolyTree = "Holy Tree (Manual · Island 4)", waypointBambooCave = "Bamboo Cave (Manual · Island 4)",
        waypointShogunIsland = "Shogun's Island (Manual · Island 4)", waypointRaids = "Raids (Manual · Island 4)",
        waypointIdle = "Choose a destination and press its button", waypointRequesting = "Requesting waypoint teleport...",
        waypointAccepted = "Teleport request accepted by the server", waypointFailed = "Waypoint teleport failed",
        waypointMissing = "RequestTeleport remote not found",
        islandTitle = "Travel islands 1-4",
        islandDesc = "Press a button to travel. The script places the portal first, then requests the island change.",
        islandLoaderName = "Script link (to resume after travel)",
        islandLoaderDesc = "Paste the raw link of the script file. It lets the script restart itself on the new island. Leave it empty and you must run the script yourself after traveling.",
        islandIdle = "Pick an island and press its button", islandRequesting = "Placing the portal and requesting travel...",
        islandAccepted = "Travel request sent, waiting for the game to move you",
        islandAcceptedNoResume = "Travel request sent (no script link set, the script stops after traveling)",
        islandPortalMissing = "ToolActivated remote not found (needed to place the portal)",
        islandPortalFailed = "Could not place the portal", islandMissing = "TeleportToIsland remote not found",
        islandFailed = "Island travel failed",
        islandBtn1 = "To Island 1: Stonewake's Cross", islandBtn2 = "To Island 2: Forgotten Kingdom",
        islandBtn3 = "To Island 3: Frostspire Expanse", islandBtn4 = "To Island 4: Crimson Sakura Isles",
        tabGuild = "Guild", cardGuildTravel = "Teleport to Guild Island (Manual)",
        cardGuildTravelDesc = "Manually travel to or leave your guild island. Start Farm is not required. Leaving the island does not leave your guild.",
        cardGuildLeave = "Leave Guild Island (Manual)", guildLeaveRequesting = "Requesting to leave the guild island...",
        guildLeaving = "Leaving the guild island...", guildLeaveFailed = "Could not leave the guild island",
        guildLeaveMissing = "LeaveIsland remote not found",
        guildTravelIdle = "Ready to travel to your guild island", guildTravelRequesting = "Requesting guild island travel...",
        guildTraveling = "Traveling to your guild island...", guildTravelFailed = "Guild island travel failed",
        guildTravelMissing = "Guild island travel remote not found",
        guildBossTitle = "Guild Boss State", guildBossRefresh = "Refresh Guild Boss State",
        guildBossDesc = "Read GetBossState only when pressed. Times and rewards reflect the last refresh. Does not summon the boss.",
        guildBossIdle = "Press refresh to read the boss state", guildBossLoading = "Reading Guild Boss state...",
        guildBossFailed = "Could not read Guild Boss state", guildBossMissing = "GetBossState remote not found",
        guildBossYes = "Yes", guildBossNo = "No", guildBossUnknown = "—", guildBossSeconds = "%ds",
        guildBossSummary = "State: %s | Tier: %s\nHealth: %s | Members here: %s\nGuild level: %s | GuildXP: %s\nCanSummon: %s | Defeated: %s | Chest claimed: %s\nCountdown: %s | Reset: %s | Retry: %s\nPartyHealth (raw): %s\nRandomOres: Count %s, Amount %s",
        guildBossRewards = "Rewards", guildBossBonus = "Bonus", guildBossRewardLine = "%s x%s",
        guildBossChance = " (Chance: %s, raw)",
        tabFrostbound = "Frostbound", cardFrostbound = "Auto Frostbound Workshop", cardFrostboundRetry = "Auto Retry after boss dies",
        cardFrostboundRetryDesc = "Automatically start a new Frostbound run after the boss dies or the run ends",
        frostboundStatusDoors = "Auto Frostbound [3/4]: Flying to the big doors",
        frostboundStatusDoorWait = "Auto Frostbound [3/4]: Waiting for the big doors to load...",
        cardNoclip = "Noclip (walk through walls)", cardNoclipDesc = "Disable your character's collision so you can walk through floors/walls. Stays on until you turn it off",
        tabRock = "Farm Rock", tabMonster = "Monster",
        tabRockDesc = "Mine rocks by selected zone/ore + auto sell",
        tabMonsterDesc = "Hit monsters in Living by selected list",
        cardZone = "Target zones", cardZoneDesc = "Pick one or more zones, none = all zones",
        cardMob = "Target mobs", cardMobDesc = "Same names / trailing numbers (a1 a2 a3) merge into one entry, none = all. Number = how many found",
        cardMobZone = "Mob zones", cardMobZoneDesc = "Uses the same zone list as mining. Only mobs near that zone's rocks are hit, none = all zones",
        cardSell = "Auto sell", cardSellDesc = "Sells ores silently through the game sell remote using the selected rarities. Does not open the sell UI. Favourited ores are never sold",
        cardSellEssence = "Sell Essence", cardSellEssenceDesc = "Sells Essence in the Essence tab of the sell UI using the selected rarities",
        cardSellRune = "Sell Rune", cardSellRuneDesc = "Sells Rune in the Rune tab of the sell UI using the selected rarities",
        cardSellQuest = "Sell Quest", cardSellQuestDesc = "Sells items in the Quest tab of the sell UI using the selected rarities (off by default to protect quest items)",
        cardSellConsumables = "Sell Consumables", cardSellConsumablesDesc = "Sells items in the Consumables tab of the sell UI using the selected rarities (off by default to protect usable items)",
        cardMineLoadout = "Mining loadout", cardMineLoadoutDesc = "Auto switch loadout before mining. 0 = off, 1-6 = slot in Loadouts > Chips",
        cardMobLoadout = "Mob loadout", cardMobLoadoutDesc = "Auto switch loadout before hitting mobs. 0 = off, 1-6 = slot in Loadouts > Chips",
        loadoutNone = "No loadout",
        cardRarity = "Rarities to sell", cardRarityDesc = "Pick one or more rarities from the game, none = sell nothing. Favourited ores are never sold",
        rarityNone = "Sell none (not picked)", allRaritiesBtn = "Clear selected rarities", refreshRarities = "Refresh rarity list",
        searchPlaceholder = "Search...", searchNone = "No matching items",
        cardSpeed = "Fly speed", cardSpeedDesc = "Studs per second, 1-100. Higher = more risk of a kick",
        cardLang = "Language", cardLangDesc = "Switch the menu language: ไทย / English", valLang = "English",
        cardOre = "Wanted ores", cardOreDesc = "Skips rocks without a selected ore, none = mine every rock. The list grows as new ores are seen",
        oreAll = "All ores", allOresBtn = "All ores (clear selection)", refreshOres = "Refresh ore list",
        cardSkip = "Rocks to ore-check", cardSkipDesc = "Ticked rocks: hit until ore shows, leave if it does not match. Others mine normally. None ticked = check all",
        skipNone = "Check all", allSkipBtn = "Check all rocks (clear selection)", refreshSkip = "Refresh rock list",
        cardCrit = "Hit crits", cardCritDesc = "Stands in front of the rock's critical spot (RockCritical) and faces it so the hit lands on that part",
        cardAttackSide = "Attack / mine side", cardAttackSideDesc = "Position relative to the target center (rock = pivot of the model e.g. Medium Red Crystal, mob = mob part, boss = boss hitbox part), always facing the center: Top = above center looking down / Side = beside center horizontally / Bottom = below center looking up",
        valSideTop = "Top", valSideSide = "Side", valSideBottom = "Bottom",
        cardAttackOffset = "Offset studs (X/Y/Z)", cardAttackOffsetDesc = "Stud offset from the target center (mob/rock/boss), -50 to 50: X = left/right, Y = up/down (Top uses +Y, Bottom uses -Y, Side uses X/Z as horizontal distance, or |Y| sideways when X/Z = 0), Z = front/back",
        cardAttackOffsetX = "offset X (studs)", cardAttackOffsetY = "offset Y (studs)", cardAttackOffsetZ = "offset Z (studs)",
        showUi = "Show UI (Ctrl)",
        selling = "Selling ores...", noSellItems = "No ores for the selected rarities (Fav skipped)",
        sellUiMissing = "SellAnywhere remote not found",
        sellUiKeepBlocked = "Cannot sell via UI while Keep per ore > 0 without a sell remote",
        sold = "Sold",
        sellNextIn = "Next sell in %ds",
        sellNextOff = "Auto sell: off",
        sellNextStopped = "Auto sell: waiting for Start Farm",
        sellNextBusy = "Next sell: waiting for another addon",
        sellLastOk = "Last round: sold %d items",
        sellLastFail = "Last round: sell failed (%s)",
        sellLastNone = "Last round: no items for selected rarities",
        sellLastNever = "Last round: not sold yet",
        sellLastSelling = "Last round: selling...",
        sellAgo = "%ds ago",
        sellError = "error",
        sellNowBtn = "Sell now (Manual Test)",
        cardSellTimer = "Auto sell timer (s)", cardSellTimerDesc = "Loop interval for auto selling ores, 1-180 seconds (default 60)",
        cardKeep = "Keep per ore", cardKeepDesc = "Keep this many of each ore (in selected rarities), sell the extra. 0 = sell all",
        unstuck = "Stuck too long, skipping this rock", noRockSkipped = "Remaining rocks are skipped, waiting for respawn...",
        cardParry = "Auto parry (key P)", cardParryDesc = "Blocks automatically when a mob starts an attack, while holding a weapon (uses StartBlock)",
        cardParryDelay = "Parry timing (ms)", cardParryDelayDesc = "Delay before the first tap after the mob starts attacking, 0-2000 (default 120)",
        cardComet = "Auto comet (key C)", cardCometDesc = "If a Comet Rock exists, fly to it and mine it before other work",
        cardCometDelay = "Comet hit delay (ms)",
        cardCometDelayDesc = "Delay between comet hits, 80-2000 (default 250)",
        cardSanta = "Auto collect Santa Gift", cardSantaDesc = "If a gift exists in workspace.Debris.SantaGifts, fly into its Box to collect it before other work",
        cardSantaTimeout = "Santa Gift timeout (s)", cardSantaTimeoutDesc = "Skip a gift if it does not disappear after touching for this many seconds, 5-120 (default 15)",
        santaStatusWait = "Waiting for Santa Gift", santaStatusFound = "Santa Gift found - flying to collect", santaStatusSkip = "Skipping stuck Santa Gift", santaStatusOff = "Off",
        cardPotion = "Auto potion", cardPotionDesc = "Drinks LuckPotion2 + MinerPotion2 every interval. When empty, flies to the shop to buy more and returns to farming",
        cardPotionInterval = "Potion interval (min)", cardPotionIntervalDesc = "Drink potions every 1-5 minutes (default 3)",
        cardPotionBuy = "Potion buy amount", cardPotionBuyDesc = "How many potions to buy when empty, 1-10 (default 3)",
        cardForge = "Auto forge (100% Masterwork)", cardForgeDesc = "Flies to the forge, opens the forge UI, picks ores from the Stash and forges automatically. Completes Melt/Pour/Hammer at 100%, breaks the mold, clicks Accept and repeats until ores run out",
        cardForgeType = "Forge item type", cardForgeTypeDesc = "Pick Weapon, Armor, or Golem (Golem needs 10 ores, highest rarity first)",
        cardForgeOres = "Ores per forge", cardForgeOresDesc = "How many ore pieces per craft, 3-10 (default 4; Golem always uses 10). Pulled from the Stash automatically",
        cardForgePerfect = "Perfect 100% (Masterwork)", cardForgePerfectDesc = "Auto-plays the Melt/Pour/Hammer minigames at 100% accuracy",
        cardForgeSelectOres = "Ores to forge", cardForgeSelectOresDesc = "Pick one or more ores to use for forging, none = auto-pick from Stash",
        cardForgeMelt = "Auto Melt", cardForgeMeltDesc = "Auto-completes the Melt minigame",
        cardForgePour = "Auto Pour", cardForgePourDesc = "Auto-completes the Pour minigame",
        cardForgeMold = "Auto Mold", cardForgeMoldDesc = "Auto-clicks Debris.Mold to break the mold",
        cardForgeHammer = "Auto Hammer", cardForgeHammerDesc = "Auto-hits Hammer notes and Debris SwordGlow",
        cardForgeAccept = "Auto Accept", cardForgeAcceptDesc = "Auto-clicks Accept on the Forge EndScreen",
        cardBoss = "Auto boss (key B)", cardBossDesc = "Requires Start Farm: Auto Boss loops through the selected bosses one by one (needs the script link), travels islands by itself, warps to the boss spot, creates the party, picks the tier, activates and fights. Waits while a Comet exists",
        cardBossTarget = "Bosses to farm (multi-select)", cardBossTargetDesc = "Pick one or more bosses. The script loops in order Skeleton King -> Golem -> Asura's Incarnate and travels islands by itself. Each boss has its own cooldown. Turn Auto Boss off and wait for the current cycle to finish before changing the list",
        bossTargetSkeleton = "Skeleton King (Island 2)", bossTargetGolem = "Golem (Island 3)", bossTargetAsura = "Asura's Incarnate (Island 4)",
        bossTargetBusy = "Turn Auto Boss off and wait for the current cycle before changing targets",
        cardBossTravel = "Method to reach the boss", cardBossTravelDesc = "Pick the method used every time: Waypoint = warp to the spot near the boss first, then fly the short rest of the way to the party gate / Tween = fly straight to the party gate only, no warp",
        bossTravelWaypoint = "Waypoint (warp + short fly)", bossTravelTween = "Tween (fly only)",
        bossWaypointMissing = "Auto Boss: RequestTeleport remote not found (waypoint warp)",
        bossWaypointFailFmt = "Auto Boss: Warp to %s failed: %s",
        cardBossTier = "Boss tier (1-4)", cardBossTierDesc = "Tier is set per boss (1-4): Skeleton King defaults to 1, Golem defaults to 1, Asura defaults to 3",
        cardBossTierSkeleton = "Skeleton King tier (1-4)", cardBossTierGolem = "Golem tier (1-4)", cardBossTierAsura = "Asura's Incarnate tier (1-4)",
        cardBossCd = "Boss cooldown wait (s)", cardBossCdDesc = "Cooldown period applied the same way to all 3 bosses, 600-3600 seconds. Each boss tracks its own cooldown time",
        bossReady = "Ready",
        bossCooldownFmt = "On cooldown, waiting until %s (%ds left)",
        bossCooldownBossFmt = "%s on cooldown, waiting until %s (%ds left)",
        bossDeadWait = "Character died, waiting to respawn", bossFightTimeout = "Fight time is up, ending the cycle", bossGone = "Boss is gone, ending the cycle",
        bossMiningShield = "Breaking the boss shield", bossAttack = "Fighting the boss", bossNoWeapon = "No weapon in your bag",
        bossFailPauseFmt = "This boss failed several times in a row, paused for %ds then moves on to the next boss or farming",
        bossIslandWait = "Auto Boss: Waiting for the island to load...", bossTravelIslandFmt = "Auto Boss: Traveling to Island %d",
        bossTravelFailed = "Auto Boss: Island travel failed",
        bossTravelNoApi = "Auto Boss: this executor has no queue_on_teleport, cannot resume after traveling",
        bossTravelNoQueue = "Auto Boss: set the script link first so it can resume after traveling",
        bossTeleporting = "Auto Boss: Travel request sent, waiting for the new island",
        bossWaypointFmt = "Auto Boss: Warping to %s",
        bossGateMissing = "Auto Boss: Boss party gate not found", bossFly = "Auto Boss: Flying to boss party gate",
        bossFlyFailed = "Auto Boss: Could not reach the boss party gate",
        bossCreatePartyFmt = "Creating party: %s", bossCreatePartyFailFmt = "CreateParty failed: %s",
        bossSetTierFmt = "Selecting tier %d", bossSetTierFailFmt = "SetTier failed: %s",
        bossArenaLoadingFmt = "Entering the arena (%s)", bossActivating = "Confirming the room, waiting for the warp",
        bossActivateFailFmt = "Activate failed: %s", bossNoBossInRoom = "Boss not in the room, waiting for the next cycle",
        bossWaitRespawn = "Waiting to respawn", bossNoPartyRemote = "PartyService remote not found",
        bossInRoom = "Inside the boss room", bossErrorFmt = "error: %s",
        grpCombat = "Auto Parry / Auto Comet",
        grpBoss = "Auto Boss",
        grpPotion = "Auto Potion",
        grpForge = "Auto Forge",
        grpClaim = "Auto Claim Rewards",
        cardClaimCodex = "Auto claim Codex", cardClaimCodexDesc = "Calls CodexService.RF.ClaimAll to claim Codex rewards. Runs at once when the toggle turns on",
        cardClaimMail = "Auto claim Mail", cardClaimMailDesc = "Reads GetMailbox and claims only claimable, unclaimed, unexpired mails. Does not require the Mailbox window to be open",
        cardClaimLevel = "Auto claim Level Rewards", cardClaimLevelDesc = "Calls LevelRewardsService.RF.ClaimAll to claim level rewards",
        cardClaimMedal = "Auto claim Medal Quest", cardClaimMedalDesc = "Calls MedalQuestService.RF.Check then Claim to claim medal rewards",
        cardClaimQuestBoard = "Auto claim Quest Board", cardClaimQuestBoardDesc = "Calls QuestBoardService.RF.ClaimQuest and ClaimChest to claim quest board rewards",
        cardClaimInterval = "Claim interval (s)", cardClaimIntervalDesc = "How often to check and claim rewards, 5-600 seconds (default 30)",
        grpDungeon = "Auto Dungeon",
        cardDungeon = "Auto dungeon",
        cardDungeonDesc = "Enter a dungeon automatically: click the EventPage.DungeonView card, call ChooseTier, matchmake with MatchmakingService (Search/GetState/Respond), call DungeonService.Enter, and press the DungeonReturn/DungeonSealed ProximityPrompt. Logs with [AutoDungeon]",
        cardDungeonIndex = "Dungeon number (1-2)", cardDungeonIndexDesc = "Selects the Dungeon_1 or Dungeon_2 button in EventPage.DungeonView",
        cardDungeonTier = "Dungeon tier (1-10)", cardDungeonTierDesc = "Argument sent to DungeonService.RF.ChooseTier",
        cardDungeonDelay = "Dungeon retry interval (s)", cardDungeonDelayDesc = "Try to enter the dungeon again every N seconds, 3-120 (default 10)",
        cardDungeonStay = "Dungeon stay time (s)", cardDungeonStayDesc = "Stay inside this long before pressing the DungeonReturn ProximityPrompt, 5-600 (default 45)",
        grpRaid = "Auto Raid / Abyss (Boss)",
        cardAbyss = "Auto Abyss",
        cardAbyssDesc = "Enter Abyss automatically. On/off is separate from Start Farm and Raid",
        cardRaid = "Auto raid",
        cardRaidDesc = "Enter a Raid (Eclipse Temple) or Abyss (Tower Of Hell) automatically: create a room with MatchmakingService.RF.Search(name, diff, size, 0), wait for the warp into the arena, fight mobs/boss using markers (PlayerSpawn/Markers/*/MobSpawn/AbyssSpawns/BossSpawn), handle Revive/Vote/Card, skip cutscenes, and exit when the run ends. Logs with [AutoRaid] (falls back to the old ProximityPrompt if Search fails)",
        cardRaidMode = "Raid / Abyss mode",
        cardRaidModeDesc = "Raid = workspace.RaidLevels (Eclipse Temple) or OldRaidLevel, Abyss = workspace.AbyssArenas (Tower/Goblin/Island4/Island3)",
        valRaid = "Raid (Tower of Hell)", valAbyss = "Abyss (AbyssArenas)",
        cardRaidDelay = "Raid retry interval (s)", cardRaidDelayDesc = "Try to enter the raid/abyss again every N seconds, 3-120 (default 10)",
        cardRaidMax = "Raid max time (s)", cardRaidMaxDesc = "Stay inside the arena at most this long before leaving, 30-1800 (default 240)",
        cardRaidDiff = "Raid difficulty (1-5)", cardRaidDiffDesc = "Eclipse Temple difficulty sent in Search: 1 Normal, 2 Epic, 3 Legendary, 4 Mythic, 5 Hardcore",
        cardRaidSize = "Raid party size (1-4)", cardRaidSizeDesc = "Party size sent in Search for Eclipse Temple (1-4)",
        cardAbyssDiff = "Abyss difficulty (1-15)", cardAbyssDiffDesc = "Tower Of Hell difficulty sent in Search (1-15)",
        cardAbyssSize = "Abyss party size (1-4)", cardAbyssSizeDesc = "Party size sent in Search for Tower Of Hell (1-4)",
        cardClaimDaily = "Auto claim Daily Login", cardClaimDailyDesc = "Calls DailyLoginService.RF.Claim to claim the daily login reward",
        cardClaimAltar = "Auto claim Twilight Altar", cardClaimAltarDesc = "Calls TwilightAltarService.RF.Offer then ClaimDaily to claim altar rewards",
        cardClaimGroup = "Auto claim Group Reward", cardClaimGroupDesc = "Calls GroupRewardService.RF.Check then Claim to claim group rewards",
        cardClaimSeasonal = "Auto Collect Present (Event UI)", cardClaimSeasonalDesc = "Clicks Open1-3 only when the game shows them ready. Uses the poll rate below. No Start Farm required; does not fly to Santa Gifts",
        cardClaimSeasonalMinReady = "Wait for gifts ready (1-3)", cardClaimSeasonalMinReadyDesc = "Clicks only when that many gift buttons are ready together (1=claim on the first, 3=wait for all three). While the count is short it waits for the next check, and the event page must stay open",
        cardClaimSeasonalPoll = "Event page check rate (s, 1-60)", cardClaimSeasonalPollDesc = "Present only, default 2s (the shared 30s Claim interval made it feel slow). Other claims such as Mail/Codex keep their own interval",
        cardClaimReturning = "Auto claim Returning Event", cardClaimReturningDesc = "Calls ReturningEventService.RF.ClaimQuest and ClaimTier to claim returning event rewards",
        grpExtras = "Auto Extras (free/safe)",
        cardExMastery = "Auto Mastery (Claim + UseDouble)", cardExMasteryDesc = "Calls MasteryService.RF.Claim and UseDouble to claim rewards and use the Mastery bonus",
        cardExCraft = "Auto Craft (check finished)", cardExCraftDesc = "Calls OreCraftService.RF.CheckCraftCompletions to collect finished crafts",
        cardExGuild = "Auto Guild (requests/invites/buff)", cardExGuildDesc = "Calls GuildService.RF.HandleRequest, AnswerInvite(true), ActivateBuff (never touches Donate/Kick/Leave/Disband)",
        cardExEventChest = "Auto Event Chest", cardExEventChestDesc = "Calls SignatureEventService.RF.GetChests then ClaimChest for unopened chests",
        cardExAccessory = "Auto Accessory Chest", cardExAccessoryDesc = "Calls AccessoryService.RF.OpenChest (fallback UseChest) to open accessory chests",
        cardExEnhance = "Auto Enhance (min chance)", cardExEnhanceDesc = "Calls EnhanceService.RF.GetUpgradeRequirements then EnhanceEquipment only for items whose CalculateSuccessChance is at least 50% (no data = no action)",
        cardExRestartWarn = "Auto Server Restart warning", cardExRestartWarnDesc = "Calls ServerRestartService.RF.Active to check and log a warning before server restart (does not reconnect)",
        cardExInterval = "Extras interval (s)", cardExIntervalDesc = "How often to run Auto Extras, 15-600 seconds (default 60)",
        cardExScan = "Scan remotes in this map", cardExScanDesc = "Lists the remotes (channels the script uses to send commands to the game) visible in this map. View only: it sends nothing to the game and shows only names, not the values sent",
        cardExScanNow = "Scan now", cardExScanCopy = "Copy scan result",
        scanIdle = "Press Scan to list the remotes in this map", scanFound = "Scan finished. See the details in the console below or press Copy",
        scanFailed = "Could not read the remote list. Press Scan again",
        scanCopyDone = "Scan result copied. You can paste it in chat", scanCopyEmpty = "Nothing scanned yet. Press Scan first, then Copy",
        scanCopyNoApi = "Your executor cannot copy for you. Take a screenshot of the console instead",
        scanRepHead = "Found %d remotes (Knit %d / other %d)", scanRepKnit = "Knit:", scanRepOther = "Other (not Knit):",
        cardExCheck = "Map check at startup", cardExCheckDesc = "At startup the script checks that the important things in this map still exist (remotes, waypoint pads, boss room gates). If something is missing it tells you which feature is affected. View only: it turns nothing off and changes nothing",
        checkRunning = "Checking important things in this map...", checkFailed = "Map check failed (see details in console)",
        checkAllOk = "Map check: everything is there, main features should work",
        checkMissingHead = "Map check: %d missing. Features that use them will not work, the rest still work",
        checkLine = "• Missing %s — used by: %s",
        checkFeatIsland = "Island travel 1-4", checkFeatWaypoint = "Waypoint teleport (Misc > Teleport buttons / Auto Boss)",
        checkFeatBoss = "Auto Boss", checkFeatMining = "Rock mining (zone and current island lookup)",
        checkFeatRaid = "Auto Raid (Raid mode)", checkFeatRaidAbyss = "Auto Raid (Abyss mode)",
        cardRaidRevive = "Auto revive when downed", cardRaidReviveDesc = "Calls RaidService.Revive when ReviveOffer arrives",
        cardRaidVote = "Auto vote", cardRaidVoteDesc = "Calls RaidService.GetVotes then Vote for the first option on VoteUpdated",
        cardRaidSkipCutscene = "Auto skip cutscene", cardRaidSkipCutsceneDesc = "Calls RaidService.SkipCutscene on Raid enter and on RaidRestarted",
        cardRaidLeave = "Leave Raid / Abyss now", cardRaidLeaveDesc = "Calls GoToIsland (Raid) or AbyssService.Leave (Abyss) immediately",
        cardAbyssPick = "Auto pick card", cardAbyssPickDesc = "Calls AbyssService.PickCard(1) when CardOffer arrives",
        cardAbyssReroll = "Reroll cards before picking", cardAbyssRerollDesc = "Calls AbyssService.RerollCards before PickCard(1) (best-effort, see [AutoRaid] log)",
        cardAbyssStopFloor = "Stop / leave at floor (0 = off)", cardAbyssStopFloorDesc = "Checks AbyssService.GetInfo every 5s and leaves Abyss when the floor is reached",
        cardAbyssHealPct = "Collect Heal Orb below HP (%)", cardAbyssHealPctDesc = "Flies to a HealOrb in Abyss when HP drops below this percent, 10-95",
        cardAbyssLeave = "Leave Abyss now", cardAbyssLeaveDesc = "Fires the AbyssReturn prompt or calls AbyssService.Leave immediately",
        cardDungeonLeave = "Leave Dungeon now", cardDungeonLeaveDesc = "Presses the DungeonReturn or DungeonSealed ProximityPrompt immediately",
        cardCraftNow = "Check / claim finished crafts now", cardCraftNowDesc = "Calls OreCraftService.CheckCraftCompletions immediately",
        cardExRunes = "Auto put best runes", cardExRunesDesc = "Calls RunesmithService.GetState and RuneService.GetPriceInfo then tries RuneService.PurchaseAttach (best-effort, see [AutoExtras] log)",
        cardRunesNow = "Scan runes now", cardRunesNowDesc = "Calls RunesmithService.GetState and logs rune data",
        cardExEnhanceMin = "Minimum success chance (%)", cardExEnhanceMinDesc = "Skip enhancing when CalculateSuccessChance is below this, 5-100 (default 50)",
        cardExSeal = "Auto use FailStack Seal", cardExSealDesc = "Calls EnhanceService.SealFailStack when chance is below 100% before enhancing",
        cardEnhanceNow = "Enhance one round now", cardEnhanceNowDesc = "Runs Auto Enhance once immediately",
        cardMulti = "Auto rotate Abyss <-> Dungeon", cardMultiDesc = "Turns Abyss and Dungeon modes on/off in turns using the times below (see [AutoMulti] log)",
        cardMultiAbyssMin = "Abyss time (minutes)", cardMultiAbyssMinDesc = "Play Abyss this many minutes before switching to Dungeon, 1-180",
        cardMultiDungeonMin = "Dungeon time (minutes)", cardMultiDungeonMinDesc = "Play Dungeon this many minutes before switching to Abyss, 1-180",
        cardUiTheme = "UI theme", cardUiThemeDesc = "Changes the window color scheme immediately (Dark Red / Aether / Light / Midnight / Emerald / Sakura)",
        cardUiOpacity = "Window transparency (%)", cardUiOpacityDesc = "0 = solid, 80 = most transparent (see the game behind the window)",
        grpRace = "Auto Reroll Race",
        cardRaceReroll = "Auto Reroll Race", cardRaceRerollDesc = "Calls RaceService.RF.Reroll(currentRace, targetRace) repeatedly until the selected race is obtained (result read from the remote's return value)",
        cardRaceTargets = "Target races", cardRaceTargetsDesc = "Pick the races to stop on (none = keep rerolling until you turn it off)",
        raceNone = "None selected (keep rerolling)", refreshRaces = "Refresh race list",
        cardRaceNow = "Reroll once (Manual)", cardRaceNowDesc = "Calls Reroll once and logs the result",
        raceStatusRolling = "Race: rolled %s ...", raceStatusGot = "Race: got %s (target) - stopped",
        raceStatusError = "Race: error %s",
    },
}
function Fn.L(key) return TEXT[CFG.lang][key] end

------------------------------------------------------------
-- 3) state / helpers
------------------------------------------------------------
local alive        = true
local regenActive  = false
local regenGoal    = nil
local REGEN_TRIGGER = 30
local REGEN_TARGET  = 90
local REGEN_Y       = 80
local skipped      = setmetatable({}, { __mode = "k" }) -- weak key: หิน/มอนถูกทำลายแล้วไม่ค้างในตาราง
local skipHP       = setmetatable({}, { __mode = "k" }) -- HP ตอนที่ข้ามหิน ไว้เช็คว่าเลือดรี/เปลี่ยนแล้วหรือยัง
function Fn.clearRockSkips()
    for k in pairs(skipped) do skipped[k] = nil end
    for k in pairs(skipHP) do skipHP[k] = nil end
end
local rockCache    = {}
local lastScan     = 0
local hoverCF      = nil
local hoverAppliedPos = nil
local critFn       = nil
local attackFaceUntil = 0 -- attackMonster เป็นเจ้าของการหันระหว่างตีมอน
local combatActive = false -- true ระหว่าง combatAttack (addon ใช้วิธีตีแบบ Auto Farm) -> critFn ทำงานได้แม้ addonBusy
local HOVER_RENDER_STEP = "ForgeMineSellMovement"
local charConn     = nil
local hideConn     = nil
local oreWatchConn = nil
local indexWatchConn = nil
local uiHidden     = false
-- watchdog: เก็บเวลาที่ "ขยับ/ตีโดน" ล่าสุด ถ้านิ่งนานเกิน CFG.watchdogSeconds จะสั่งเลิกหินก้อนนี้
local lastProgress = os.clock()
local abortRock    = false
local lastHoverPos = Vector3.new(0, 0, 0)
function Fn.markProgress() lastProgress = os.clock() end
-- นาฬิกา wall-clock (tick/os.time) สำหรับนับช่วงเวลา ไม่ใช้ os.clock (นับ CPU time เพี้ยนตอน lag)
function Fn.wallNow()
    if typeof(tick) == "function" then
        local ok, t = pcall(tick)
        if ok and type(t) == "number" then return t end
    end
    return os.time()
end
-- ตารางกลางที่ตัวหลักกับ addon (Parry / Boss / Comet) ใช้คุยกัน แทน genv.__AutoXxx เดิม
--   ms/parry/boss/comet = API ของแต่ละส่วน, cfg = CFG ของ addon (เซฟรวมไฟล์เดียว)
--   loaded = ค่าที่อ่านจากไฟล์ config ตอนเริ่ม, toolSwapUntil = parry กำลังสลับมือ (main อย่าแย่งหยิบ)
local Addons = { ms = nil, parry = nil, boss = nil, comet = nil, potion = nil, forge = nil, dungeon = nil, raid = nil, frostbound = nil, cfg = {}, loaded = {}, toolSwapUntil = 0, firstRun = false }

-- ค้นหา remote ของ Knit จากทุก path ที่เกมใช้ (RS / RS.Packages / RS.Shared / RS.Shared.Packages)
-- ใช้ร่วมกันทุก addon แทนการฮาร์ดโค้ด RS.Shared อย่างเดียว
-- แคช remote ที่เคยหาเจอ (เช็ค .Parent ทุกครั้ง เกมเปลี่ยน/ลบแล้วหาตัวใหม่)
local knitRemoteCache = {}
function Addons.findKnitRemote(serviceName, remoteName)
    local ck = tostring(serviceName) .. "|" .. tostring(remoteName)
    local cached = knitRemoteCache[ck]
    if cached and cached.Parent then return cached end
    local roots = { RS }
    local packages = RS:FindFirstChild("Packages")
    local shared = RS:FindFirstChild("Shared")
    if packages then roots[#roots + 1] = packages end
    if shared then
        roots[#roots + 1] = shared
        local sharedPackages = shared:FindFirstChild("Packages")
        if sharedPackages then roots[#roots + 1] = sharedPackages end
    end
    for _, root in ipairs(roots) do
        if root then
            local okSvc, svc = pcall(function() return root:FindFirstChild(serviceName) or root:FindFirstChild(serviceName, true) end)
            if okSvc and svc then
                local rf = svc:FindFirstChild("RF")
                local r = (rf and rf:FindFirstChild(remoteName)) or svc:FindFirstChild(remoteName, true)
                if r then knitRemoteCache[ck] = r; return r end
            end
        end
    end
    local packages = RS:FindFirstChild("Packages")
    local remote = packages and packages:FindFirstChild(remoteName, true)
    if remote then knitRemoteCache[ck] = remote end
    return remote
end

function Fn.addonProbe(ad, name)
    if not ad then return false end
    local fn = ad[name]
    if type(fn) ~= "function" then return false end
    local ok, v = pcall(fn)
    return ok and v == true
end
-- true เมื่อ Auto Dungeon กำลังอยู่ในดัน (matchmaking/inside): addon ที่ขยับตัวอื่นต้องหยุดรอ
-- ใช้ isBusy เท่านั้น (ไม่ fallback isActive = แค่เปิดสวิตช์) กัน farm/addon อื่นรอทั้งที่ยังไม่เข้า
function Addons.dungeonBusy()
    local ad = Addons.dungeon
    if not ad then return false end
    return Fn.addonProbe(ad, "isBusy")
end
-- true เมื่อ Auto Raid/Abyss กำลังเข้า/อยู่ใน arena: addon ที่ขยับตัวอื่นต้องหยุดรอ
-- ใช้ isBusy (ไม่ใช่ isActive = แค่เปิดสวิตช์) กัน Boss/Comet/Dungeon รอทั้งที่ raid ยังไม่ได้ทำงาน
function Addons.raidBusy()
    local ar = Addons.raid
    if not ar then return false end
    return Fn.addonProbe(ar, "isBusy")
end
-- Auto Comet (มี Comet Rock) หรือ Auto Boss ที่ถึงเวลาตี (ไม่ติด cooldown) = pause farm ของ TheForge
-- ติด cooldown บอสแล้ว shouldRun() เป็น false -> กลับไป farm rock / farm monster ต่อ
local sellRunning = false -- กำลังขายผ่าน UI: farm/addon ต้องหยุดรอ
local sellBusy = false     -- กำลังขายอยู่ (กันขายซ้อน) — remote ขายไม่ต้องหยุด farm
function Fn.addonBusy()
    if regenActive then return true end
    if sellRunning then return true end
    if Fn.addonProbe(Addons.forge, "isBusy") then return true end
    if Fn.addonProbe(Addons.potion, "isBusy") then return true end
    if Fn.addonProbe(Addons.comet, "hasComet") then return true end
    if Fn.addonProbe(Addons.santa, "hasGift") then return true end
    if Addons.boss then
        if Addons.boss.shouldRun then
            if Fn.addonProbe(Addons.boss, "shouldRun") then return true end
        elseif Fn.addonProbe(Addons.boss, "getEnabled") then
            return true
        end
    end
    if Fn.addonProbe(Addons.dungeon, "isBusy") then return true end
    if Fn.addonProbe(Addons.raid, "isBusy") then return true end
    if Fn.addonProbe(Addons.frostbound, "isEnabled") then return true end
    if Fn.addonProbe(Addons.race, "isBusy") then return true end
    return false
end
-- Auto Comet (มี Comet Rock) หรือ Auto Boss ที่ถึงเวลาตี (ไม่ติด cooldown) = pause farm ของ TheForge
-- ติด cooldown บอสแล้ว shouldRun() เป็น false -> กลับไป farm rock / farm monster ต่อ
local gui, statusLabel, startBtn, sellBtn, langBtn, speedLabel, zoneBtn, zoneFrame, tabRockBtn, tabMobBtn, modeAccent, modeSubtitle, mobBtn, mobFrame, oreBtn, oreFrame, mainFrame, showUiBtn, rarityBtn, rarityFrame, skipBtn, skipFrame, mobZoneBtn, mobZoneFrame, loadoutUI = {}
local dropdownSearch = {zone="", ore="", mob="", rarity="", skip="", mobzone=""}
local dropdownSearchBox = {}
function Fn.searchMatches(kind, text)
    local q = dropdownSearch[kind]
    if not q or q == "" then return true end
    return text:lower():find(q:lower(), 1, true) ~= nil
end

local function setStatus(text)
    if type(statusLabel) == "table" then
        for _, lab in ipairs(statusLabel) do
            if lab and lab.UpdateName then pcall(lab.UpdateName, lab, text) end
        end
    elseif statusLabel and statusLabel.UpdateName then
        pcall(statusLabel.UpdateName, statusLabel, text)
    elseif statusLabel then
        statusLabel.Text = text
    end
end

function Fn.getRemote(service, name)
    return Addons.findKnitRemote(service, name)
end

local function hrp(): any
    local c = lp.Character
    return c and c:FindFirstChild("HumanoidRootPart")
end

function Fn.getTool()
    local c = lp.Character
    return c and c:FindFirstChildOfClass("Tool")
end

------------------------------------------------------------
-- 4) เดินทาง / movement + ถือเครื่องมือ
------------------------------------------------------------
local function getHumanoid()
    local c = lp.Character
    return c and c:FindFirstChildOfClass("Humanoid")
end

function Fn.hpPercent()
    local h = getHumanoid()
    if not h or not h.MaxHealth or h.MaxHealth <= 0 then return 100 end
    return (h.Health / h.MaxHealth) * 100
end

function Fn.allTools()
    local list = {}
    local c = lp.Character
    if c then
        for _, t in ipairs(c:GetChildren()) do
            if t:IsA("Tool") then table.insert(list, t) end
        end
    end
    local bp = lp:FindFirstChildOfClass("Backpack")
    if bp then
        for _, t in ipairs(bp:GetChildren()) do
            if t:IsA("Tool") then table.insert(list, t) end
        end
    end
    return list
end

function Fn.isPickaxeTool(t)
    return t.Name == CFG.mineArg or t.Name:lower():find("pickaxe") ~= nil
end

function Fn.equipTool(t, delaySec)
    if not t then return false end
    local char = lp.Character
    if char ~= nil and t.Parent == char then return true end
    local hum = getHumanoid()
    if not hum then return false end
    local ok = pcall(function() hum:EquipTool(t) end)
    if not ok then return false end
    local delay = delaySec or 0.12
    if delay > 0 then task.wait(delay) end
    return char ~= nil and t.Parent == char and lp.Character == char
end

function Fn.heldToolMatches(wantPickaxe)
    local t = Fn.getTool()
    return t ~= nil and Fn.isPickaxeTool(t) == wantPickaxe
end

function Fn.equipHotbar(n, wantPickaxe)
    local pg = lp:FindFirstChildOfClass("PlayerGui")
    local slot = pg and pg:FindFirstChild("BackpackGui")
    slot = slot and slot:FindFirstChild("Backpack")
    slot = slot and slot:FindFirstChild("Hotbar")
    slot = slot and slot:FindFirstChild(tostring(n))
    if not slot then return false end
    if not slot:IsA("GuiButton") then return false end
    if type(firesignal) ~= "function" then return false end
    -- ห่อ pcall กัน executor ที่ firesignal ใช้ไม่ได้หรือ signal ไม่มีจริง
    if not pcall(firesignal, slot.MouseButton1Click) then return false end
    task.wait(0.2)
    return Fn.heldToolMatches(wantPickaxe)
end

function Fn.equipWeaponTool()
    if Fn.equipHotbar(2, false) then return true end
    for _, t in ipairs(Fn.allTools()) do
        if not Fn.isPickaxeTool(t) and Fn.equipTool(t, 0.15) then return true end
    end
    return false
end

function Fn.equipPickaxeTool()
    if Fn.equipHotbar(1, true) then return true end
    for _, t in ipairs(Fn.allTools()) do
        if Fn.isPickaxeTool(t) then return Fn.equipTool(t, 0.15) end
    end
    return false
end

function Fn.ensureModeTool()
    local wantPickaxe = (CFG.mode ~= "mob")
    if Fn.heldToolMatches(wantPickaxe) then return Fn.getTool() end
    if wantPickaxe then
        Fn.equipPickaxeTool()
    else
        Fn.equipWeaponTool()
    end
    if Fn.heldToolMatches(wantPickaxe) then return Fn.getTool() end
    return nil
end

Addons.collision = (function()
    local owners = {}
    local saved = setmetatable({}, { __mode = "k" })
    local parts = {}
    local stepConn, descConn, charConn

    local function restore()
        for part, value in pairs(saved) do
            if part.Parent then pcall(function() part.CanCollide = value end) end
            saved[part] = nil
        end
    end

    local function apply()
        for i = #parts, 1, -1 do
            local part = parts[i]
            if not part.Parent then
                table.remove(parts, i)
            else
                if saved[part] == nil then saved[part] = part.CanCollide end
                part.CanCollide = false
            end
        end
    end

    local function track(char)
        if descConn then descConn:Disconnect(); descConn = nil end
        restore()
        parts = {}
        if not char then return end
        for _, part in ipairs(char:GetDescendants()) do
            if part:IsA("BasePart") then parts[#parts + 1] = part end
        end
        descConn = char.DescendantAdded:Connect(function(part)
            if part:IsA("BasePart") then
                parts[#parts + 1] = part
                apply()
            end
        end)
        apply()
    end

    local function stop()
        if stepConn then stepConn:Disconnect(); stepConn = nil end
        if descConn then descConn:Disconnect(); descConn = nil end
        if charConn then charConn:Disconnect(); charConn = nil end
        restore()
        parts = {}
    end

    return {
        setEnabled = function(owner, enabled)
            owners[owner] = enabled and true or nil
            -- คืน collision เฉพาะเมื่อเจ้าของคนสุดท้ายปล่อยสิทธิ์
            if next(owners) == nil then
                stop()
            elseif not stepConn then
                track(lp.Character)
                charConn = lp.CharacterAdded:Connect(track)
                stepConn = RunService.Stepped:Connect(apply)
            else
                apply()
            end
        end,
        isEnabled = function(owner) return owners[owner] == true end,
        stop = function()
            table.clear(owners)
            stop()
        end,
    }
end)()

local tweenLock = 0 -- >0 = moveTo/addonTweenTo กำลังบินอยู่ (critFn ต้องไม่แย่ง steer)
function Fn.setNoclip(on)
    Addons.collision.setEnabled("farm", on)
end

function Fn.releaseHover()
    hoverCF = nil
    hoverAppliedPos = nil
    critFn = nil
    regenGoal = nil
    Fn.setNoclip(false)
    local h = getHumanoid()
    if h then h.PlatformStand = false end
end

function Fn.startHover()
    local root = hrp()
    if not root then return end
    if not hoverCF then
        hoverCF = root.CFrame
        hoverAppliedPos = root.Position
    end
    Fn.setNoclip(true)
    local h = getHumanoid()
    if h then h.PlatformStand = true end
end

function Fn.stepToward(goal, dt)
    dt = math.min(dt or 0.016, 0.1)
    local cur   = hoverCF.Position
    local rot   = hoverCF.Rotation
    local delta = goal - cur
    local dist  = delta.Magnitude
    local step  = CFG.tweenSpeed * dt
    if dist <= step then
        hoverCF = CFrame.new(goal) * rot
        return true
    end
    hoverCF = CFrame.new(cur + delta.Unit * step) * rot
    return false
end

-- บินตรงเข้าเป้าเลย (noclip ระหว่างบิน ทะลุกำแพง/พื้นได้)
function Fn.tweenWaypoint(cur, target)
    return target
end

-- ระยะตรงจากจุดปัจจุบันถึงเป้า
function Fn.tweenPathLen(cur, target)
    return (target - cur).Magnitude
end

-- คิดเวลาเผื่อจากระยะทาง: ปัจจัย 1.6 + 6 วิ กันเฟรมกระตุก, base = เวลาขั้นต่ำ
function Fn.tweenTimeout(cur, target, base)
    local need = (cur and target) and Fn.tweenPathLen(cur, target) or 0
    return math.max(base, need / math.max(1, CFG.tweenSpeed) * 1.6 + 6)
end

-- ตัวจับเวลาการบิน: รีเซ็ตทุกครั้งที่ตัวละครขยับได้จริง (positions จริงของตัวละคร)
-- จึงไม่หมดเวลาระหว่างบินไกล แต่ถ้าติดจริงจะรู้ภายใน stall วินาที
local TWEEN_STALL = 5
function Fn.newMoveTimer(stall)
    stall = stall or TWEEN_STALL
    local r = hrp()
    local lastPos = r and r.Position or (hoverCF and hoverCF.Position)
    -- ใช้เวลาจริง (wallNow) ไม่ใช่ CPU time กันนาฬิกาเพี้ยนแล้วจับ stuck ผิดจังหวะ
    local lastTime = Fn.wallNow()
    return function()
        local cur = hrp()
        local pos = cur and cur.Position or (hoverCF and hoverCF.Position)
        if not pos then return true end
        if lastPos and (pos - lastPos).Magnitude > 0.25 then
            lastPos = pos
            lastTime = Fn.wallNow()
            return false
        end
        return Fn.wallNow() - lastTime > stall
    end
end

local nextNoclipAt = 0
local hoverDesyncAt = nil
-- ขยับก่อนกล้องอัปเดต เพื่อให้กล้องกับตัวละครใช้ CFrame ของเฟรมเดียวกัน
-- ห้าม anchor root: เกมบางส่วนไม่ขยับตัวละครที่ถูก anchor (hoverCF ไปถึงเป้าแต่ตัวจริงค้าง = วิญญาณไปก่อน)
RunService:BindToRenderStep(HOVER_RENDER_STEP, Enum.RenderPriority.Camera.Value - 1, function(dt)
    local root = hrp()
    if hoverCF and root then
        -- ไม่มีการขุดและไม่มี addon ทำงาน = ปล่อยตัวละครลงพื้น ไม่ค้างลอย
        if not CFG.mining and not combatActive and not Fn.addonBusy() then
            Fn.releaseHover()
            return
        end
        -- บังคับ noclip ซ้ำเป็นระยะ กัน part ใหม่ (เช่น Handle ของพิกแอกซ์/อาวุธที่เพิ่งถือ)
        -- หรือเกมที่ตั้ง CanCollide กลับมา ทำให้ตัวละครติดหิน/ติดกำแพงระหว่าง tween
        if Fn.wallNow() >= nextNoclipAt then
            nextNoclipAt = Fn.wallNow() + 0.1
            Fn.setNoclip(true)
            local h = getHumanoid()
            if h and not h.PlatformStand then h.PlatformStand = true end
        end
        -- เกมวาร์ปจริง (ย้ายไกลมาก/หลุดแผนที่) เท่านั้นถึงปล่อย hover
        local rp = root.Position
        -- Heartbeat อาจขยับค่าล่วงหน้าแล้ว ต้องเทียบกับ CFrame ที่เขียนเฟรมก่อน
        local reference = hoverAppliedPos or hoverCF.Position
        if (rp - reference).Magnitude > 150 or rp.Y < -150 then
            Fn.releaseHover()
            return
        end
        -- ตัวละครจริงไม่ตาม hoverCF (เช่นเกม/physics ดึงกลับ): ยึดตำแหน่งจริงของตัวเป็นหลัก
        -- กัน hoverCF วิ่งไปถึงเป้าแล้วเริ่มขุดทั้งที่ตัวยังอยู่จุดเดิม
        if (rp - reference).Magnitude > 6 then
            hoverDesyncAt = hoverDesyncAt or Fn.wallNow()
            if Fn.wallNow() - hoverDesyncAt > 0.5 then
                hoverCF = CFrame.new(rp) * hoverCF.Rotation
                hoverDesyncAt = nil
            end
        else
            hoverDesyncAt = nil
        end
        -- critFn ขับเคลื่อนเองเฉพาะเมื่อไม่มี moveTo/addonTweenTo ทำงานอยู่ (กันแย่งเป้าดึงกลับจุดเดิม)
        if regenActive and regenGoal then
            Fn.stepToward(regenGoal, dt)
        elseif critFn and tweenLock == 0 and (combatActive or not Fn.addonBusy()) then
            local ok, goal, look, pitchDeg = pcall(critFn)
            if ok and goal and look then
                Fn.stepToward(Fn.tweenWaypoint(hoverCF.Position, goal), dt)
                local pos  = hoverCF.Position
                if pitchDeg == "aim" then
                    -- หันทั้งตัวไปทิศจุด look ตรงๆ (3D): อยู่เหนือ/ใต้/ข้างจุดกึ่งกลาง -> ก้ม/เงย/แนวนอนเอง
                    local dir = look - pos
                    if dir.Magnitude > 0.05 then
                        local u = dir.Unit
                        local upVec = Vector3.new(0, 1, 0)
                        if math.abs(u.Y) > 0.98 then
                            -- มองตรงลง/ตรงขึ้น: ใช้ทิศหน้าแนวนอนเดิมเป็น up กัน CFrame.lookAt พัง (NaN)
                            local f = hoverCF.LookVector
                            upVec = Vector3.new(f.X, 0, f.Z)
                            if upVec.Magnitude < 0.05 then upVec = Vector3.new(0, 0, -1) end
                            upVec = upVec.Unit
                        end
                        hoverCF = CFrame.lookAt(pos, pos + u, upVec)
                    end
                else
                    local flat = Vector3.new(look.X, pos.Y, look.Z)
                    if (flat - pos).Magnitude > 0.05 then hoverCF = CFrame.lookAt(pos, flat) end
                    -- เอียงตัวละครทั้งตัวตามด้านที่ตี: -90 = หันลง (ตีจากข้างบน), +90 = หันขึ้น (ตีจากข้างล่าง), 0 = แนวนอน
                    if pitchDeg and pitchDeg ~= 0 then
                        hoverCF = hoverCF * CFrame.Angles(math.rad(pitchDeg), 0, 0)
                    end
                end
            end
        end
        root.CFrame = hoverCF
        hoverAppliedPos = hoverCF.Position
        if (hoverCF.Position - lastHoverPos).Magnitude > 0.2 then
            lastHoverPos = hoverCF.Position
            Fn.markProgress() -- ตัวละครกำลังบินอยู่ = ไม่ค้าง
        end
        root.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
        root.AssemblyAngularVelocity = Vector3.new(0, 0, 0)
    else
        hoverDesyncAt = nil
    end
end)

charConn = lp.CharacterAdded:Connect(function()
    hoverCF = nil
    hoverAppliedPos = nil
    regenGoal = nil
    hoverDesyncAt = nil
    tweenLock = 0
    -- รีเซ็ตสถานะที่ค้างจากตัวละครเก่า: ให้ลูปขุดเดิมเลิก และนับเวลาค้างใหม่
    abortRock = true
    attackFaceUntil = 0
    lastHoverPos = Vector3.new(0, 0, 0)
    Fn.markProgress()
end)

function Fn.moveTo(part, goalPos)
    if not part then return false end
    Fn.startHover()
    if not hoverCF then return false end
    local goal = goalPos or (part.Position + Fn.attackOffsetVec())
    local stuck = Fn.newMoveTimer()
    tweenLock = tweenLock + 1
    local ok, res = pcall(function()
        while alive and CFG.mining and hoverCF and not abortRock and not Fn.addonBusy() do
            if stuck() then
                print(("[ForgeMS][Tween] moveTo stuck %.1fs -> abort"):format(TWEEN_STALL))
                return false
            end
            local dt = RunService.Heartbeat:Wait()
            if not hoverCF then return false end
            if Fn.stepToward(Fn.tweenWaypoint(hoverCF.Position, goal), dt) then return true end
        end
        return false
    end)
    tweenLock = math.max(0, tweenLock - 1)
    return ok and res or false
end

-- tween กลาง ใช้ร่วมกันทุกฟีเจอร์ (farm / parry / comet / boss) ด้วย hoverCF + CFG.tweenSpeed ชุดเดียวกัน
function Fn.addonFaceTo(pos, force)
    if not hoverCF or not pos then return false end
    -- force = สิทธิ์สูง (AutoBoss/AutoComet/addonTweenTo)
    -- ไม่ส่ง force = AutoParry (สิทธิ์ต่ำสุด) ต้องไม่หันทับเจ้าของปัจจุบัน:
    -- crit ตอนขุด / attackMonster ระหว่างตีมอน / AutoBoss-AutoComet ระหว่างทำงาน
    if not force then
        if Fn.addonBusy() then return false end
        if critFn and CFG.mining then return false end
        if os.clock() < attackFaceUntil then return false end
    end
    local p = hoverCF.Position
    local flat = Vector3.new(pos.X, p.Y, pos.Z)
    if (flat - p).Magnitude > 0.05 then hoverCF = CFrame.lookAt(p, flat) end
    return true
end

-- targetOrFn = Vector3 หรือฟังก์ชันคืน Vector3 (สำหรับเป้าที่ขยับ เช่น comet)
function Fn.addonTweenTo(targetOrFn, stopDist, timeout, shouldContinue)
    -- ระหว่าง AutoBoss สร้างห้อง/รอวาร์ป ห้าม tween เพื่อไม่ lock CFrame ทับการวาร์ป
    local ab = Addons.boss
    if ab and ab.isWarping then
        local okW, warping = pcall(ab.isWarping)
        if okW and warping then return false end
    end
    stopDist = stopDist or 3
    -- timeout = เวลาที่ไม่ขยับได้สูงสุดต่อครั้ง (ไม่ใช่เวลารวมทั้งเส้นทาง)
    local stall = math.min(timeout or TWEEN_STALL, TWEEN_STALL)
    if stall < 0.2 then stall = 0.2 end
    Fn.startHover()
    if not hoverCF then return false end
    local stuck = Fn.newMoveTimer(stall)
    tweenLock = tweenLock + 1
    local ok, res = pcall(function()
        while alive and hoverCF do
            if regenActive then return false end
            if shouldContinue and not shouldContinue() then return false end
            if stuck() then
                print(("[ForgeMS][Tween] addonTweenTo stuck %.1fs -> abort"):format(stall))
                return false
            end
            local target = targetOrFn
            if type(target) == "function" then
                local ok2, res2 = pcall(target)
                target = ok2 and res2 or nil
            end
            if not target then return false end
            if (target - hoverCF.Position).Magnitude <= stopDist then
                Fn.addonFaceTo(target, true)
                return true
            end
            local dt = RunService.Heartbeat:Wait()
            if not hoverCF then return false end
            Fn.stepToward(Fn.tweenWaypoint(hoverCF.Position, target), dt)
            Fn.addonFaceTo(target, true)
        end
        return false
    end)
    tweenLock = math.max(0, tweenLock - 1)
    return ok and res or false
end

Boot.stopRuntime = function()
    if Addons.ms then Addons.ms.stop(); return end
    alive = false
    RunService:UnbindFromRenderStep(HOVER_RENDER_STEP)
    for _, connection in pairs({ charConn, hideConn, oreWatchConn, indexWatchConn }) do
        if connection then connection:Disconnect() end
    end
    Fn.releaseHover()
    for _, addon in pairs(Addons) do
        if type(addon) == "table" then
            local stop = addon.destroy or addon.stop
            if type(stop) == "function" then pcall(stop) end
        end
    end
end
Boot.advance(30)
------------------------------------------------------------
-- 5) หาหิน / find rocks
------------------------------------------------------------
local selectedAreas = {}
for _, n in ipairs(CFG.areas) do selectedAreas[n] = true end

function Fn.indexListFolder()
    local pg = lp:FindFirstChildOfClass("PlayerGui")
    local menu = pg and pg:FindFirstChild("Menu")
    menu = menu and menu:FindFirstChild("Frame")
    menu = menu and menu:FindFirstChild("Frame")
    menu = menu and menu:FindFirstChild("Menus")
    menu = menu and menu:FindFirstChild("Index")
    menu = menu and menu:FindFirstChild("List")
    return menu
end

function Fn.caveNameFromIndex(name)
    local prefix, cave = name:match("^([^:]+):(.+)$")
    if prefix ~= "Rocks" or not cave or cave == "" then return nil end
    cave = cave:gsub("%s*Grid%s*$", "")
    if cave == "" then return nil end
    return cave
end

function Fn.indexCaves()
    local caves, seen = {}, {}
    local list = Fn.indexListFolder()
    if list then
        for _, child in ipairs(list:GetChildren()) do
            local cave = Fn.caveNameFromIndex(child.Name)
            if cave and not seen[cave] then seen[cave] = true; table.insert(caves, cave) end
        end
    end
    table.sort(caves)
    return caves
end

-- เกาะ -> โซน (ใช้กรองโซนจาก workspace.Rocks ให้เหลือแค่เกาะปัจจุบัน)
local ISLAND_ZONES = {
    [1] = { "Island1CaveStart", "Island1CaveMid", "Island1CaveDeep", "Roof" },
    [2] = { "Island2CaveStart", "Island2CaveMid", "Island2CaveDanger1", "Island2CaveDanger2", "Island2CaveDanger3",
        "Island2CaveDanger4", "Island2CaveDeep", "Island2CaveDangerClosed", "Island2CaveLavaClosed",
        "Island2VolcanicDepths", "Island2GoblinCave" },
    [3] = { "Island3SpiderCaveStart", "Island3SpiderCaveMid", "Island3SpiderCaveMid0", "Island3SpiderCaveMid2",
        "Island3SpiderCaveMid3", "Island3SpiderCaveStart0", "Island3SpiderCaveStart2", "Island3SpiderCaveStart9",
        "Island3CavePeakStart", "Island3CavePeakStart01", "Island3CavePeakLeft", "Island3CavePeakRight",
        "Island3CavePeakEnd", "Island3CavePeakBarrier", "Island3RedCave", "Island3CorruptionCave",
        "Island3MazeStart", "Island3MazeEnd", "Iceberg" },
    [4] = {
        "I4_Bamboo_Outside_01", "Island4_Cave1_002", "I4_Bamboo_Inside_01", "I4_Bamboo_Inside_Secret",
        "I4_Bamboo_Inside_02", "I4_Bamboo_Inside_03", "I4_SpiritCave", "I4_HolyCave_01",
        "I4_HolyCave_02", "I4_HolyCave_03_1", "I4_HolyCave_03_2", "I4_HolyCave_Secret",
    },
}

-- เกาะปัจจุบันดูจาก workspace.Forges.IslandN (เช่น workspace.Forges.Island2 = เกาะ 2)
function Fn.currentIsland()
    local forges = workspace:FindFirstChild("Forges")
    if not forges then return nil, nil end
    local picks = {}
    for _, c in ipairs(forges:GetChildren()) do
        local num = tonumber(c.Name:match("^Island(%d+)$"))
        if num then table.insert(picks, { name = "Island" .. num, num = num, obj = c }) end
    end
    if #picks == 0 then return nil, nil end
    if #picks == 1 then return picks[1].name, picks[1].num end
    -- มีหลายเกาะใน Forges: เลือกเกาะที่ใกล้ตัวละครที่สุด
    local root = hrp()
    local best, bestD = picks[1], math.huge
    if root then
        for _, p in ipairs(picks) do
            local ok, pos = pcall(function()
                if p.obj:IsA("Model") then return p.obj:GetPivot().Position end
                if p.obj:IsA("BasePart") then return p.obj.Position end
                local m = p.obj:FindFirstChildWhichIsA("Model", true)
                return m and m:GetPivot().Position or nil
            end)
            if ok and pos then
                local d = (pos - root.Position).Magnitude
                if d < bestD then best, bestD = p, d end
            end
        end
    end
    return best.name, best.num
end

function Fn.areaIslandNum(areaName)
    local n = tonumber(areaName:match("^Island(%d+)")) or tonumber(areaName:match("^I(%d)_"))
    if n then return n end
    for num, zones in pairs(ISLAND_ZONES) do
        for _, z in ipairs(zones) do
            if areaName == z or areaName:find(z, 1, true) then return num end
        end
    end
    return nil
end

-- โซนที่จะขุด/ตีมอน: ใช้ชื่อโซนจริงจาก children ของ workspace.Rocks โดยตรง
-- (scanRocks ใช้ area.Name เป็นชื่อโซน ลิสต์จึงต้องตรงกับชื่อจริงใน workspace.Rocks)
function Fn.currentWorldAreas()
    local rocksRoot = workspace:FindFirstChild("Rocks")
    local names, seen = {}, {}
    local function add(n)
        if type(n) == "string" and n ~= "" and not seen[n] then
            seen[n] = true
            names[#names + 1] = n
        end
    end
    if rocksRoot then
        for _, area in ipairs(rocksRoot:GetChildren()) do add(area.Name) end
    end
    -- เฉพาะตอนยังไม่มีข้อมูลใน workspace.Rocks ค่อยใช้รายการสำรองตามเกาะ
    if #names == 0 then
        local _, islandNum = Fn.currentIsland()
        if islandNum and ISLAND_ZONES[islandNum] then
            for _, z in ipairs(ISLAND_ZONES[islandNum]) do add(z) end
        else
            for _, zs in pairs(ISLAND_ZONES) do
                for _, z in ipairs(zs) do add(z) end
            end
        end
    end
    table.sort(names)
    return names
end

function Fn.zoneNameList()
    return Fn.currentWorldAreas(), false
end

function Fn.areaAllowed(name)
    return next(selectedAreas) == nil or selectedAreas[name] == true
end

function Fn.zoneSummary()
    local n, only = 0, nil
    for k in pairs(selectedAreas) do n = n + 1; only = k end
    if n == 0 then return Fn.L("zoneAll") end
    if n == 1 then return only end
    return n .. " " .. Fn.L("zones")
end

local readRockHP

-- บันทึกการข้าม + HP ตอนนั้น / remember the skip and the rock HP at that moment
function Fn.markSkip(obj, sec)
    skipped[obj] = os.clock() + sec
    skipHP[obj] = readRockHP and readRockHP(obj) or nil
end

-- หมดเวลาข้าม หรือ HP เปลี่ยนจากตอนที่ข้าม (หินรีเลือด / มีคนขุดต่อ) = ให้ลองใหม่
function Fn.skipExpired(obj)
    local untilT = skipped[obj]
    if not untilT then return true end
    if untilT < os.clock() then
        skipped[obj] = nil
        skipHP[obj] = nil
        return true
    end
    local hp0, hp = skipHP[obj], (readRockHP and readRockHP(obj) or nil)
    if hp0 ~= nil and hp ~= nil and hp ~= hp0 then
        print(("[ForgeMS][SkipRock] hp-reset rock=%s hp %s -> %s"):format(tostring(obj.Name), tostring(hp0), tostring(hp)))
        skipped[obj] = nil
        skipHP[obj] = nil
        return true
    end
    return false
end

function Fn.rockPart(r)
    if r:IsA("BasePart") then return r end
    return r:FindFirstChildWhichIsA("BasePart", true)
end

-- จุดกึ่งกลางหิน: ใช้ pivot ของ model (เช่น "Medium Red Crystal") ถ้าเป็น part ใช้ Position
function Fn.rockCenterPos(r)
    if not r then return nil end
    if r:IsA("Model") then
        local ok, piv = pcall(function() return r:GetPivot() end)
        if ok and piv then return piv.Position end
    elseif r:IsA("BasePart") then
        return r.Position
    end
    local rp = Fn.rockPart(r)
    return rp and rp.Position or nil
end

-- ===== แร่ในหิน / ore inside a rock =====
function Fn.cleanOreName(n)
    return (tostring(n):gsub("^%s+", ""):gsub("%s+$", ""))
end

-- คีย์ชื่อแร่: ไม่สนตัวพิมพ์และช่องว่าง ใช้จับคู่ wiki / Index / attribute ของหิน
function Fn.oreNameKey(n)
    return (Fn.cleanOreName(n):lower():gsub("%s+", ""))
end

-- รายการ ore สำรองครบชุดจาก ReplicatedStorage.Data.Ore (ทุก Folder) + forgewiki.org/wiki/Ores
-- ใช้ตอนลิสต์ในเกมยังว่าง (Index/Data.Ore ยังโหลดไม่เสร็จ)
local WIKI_ORES = {
    "Aether Lotus", "Aetherit", "Aidaite", "Aite", "Amethyst", "Ancienite", "Anti Matter", "Aqujade",
    "Arcane Crystal", "Aurelia-no-Ki", "Azuryxite", "Bamboo", "Bananite", "Bismuth", "Bizzarite", "Blue Crystal",
    "Blue Gem Quill", "Boneite", "Candy Ore", "Cardboardite", "Ceyite", "Cobalt", "Coinite", "Copper",
    "Crimson Crystal", "Crimsonite", "Cryptex", "Cuprite", "Cursed Orb", "Cyanite Jade", "Dark Boneite", "Darkryte",
    "Demonite", "Desert Lapis", "Diamond", "Dorabell", "Dunewhirl Fossil", "Duquack", "Duranite", "Dustshard",
    "Earthite", "Echotite", "Emerald", "Etherealite", "Evil Eye", "Ewalkerite", "Eye Ore", "Fichillium",
    "Fichilliumorite", "Fierce Jade", "Fireatacckite", "Fireite", "Frogite", "Frost Core", "Frost Fossil",
    "Frost Star", "Fruite", "Galaxite", "Galestor", "Gargantuan", "Gold", "Golem Heart", "Graphite", "Grass",
    "Green Crystal", "Gulabite", "Heart Of The Island", "Heat Steel", "Heavenite", "Heavenly Orb", "Holy Iris",
    "Iceite", "Immortalite", "Invertite", "Iron", "Kitsunite", "Kokorite", "Kyomutite", "Kyubite", "Lapis Lazuli",
    "Larimar", "Lgarite", "Lightite", "Lucky Cat", "Magenta Crystal", "Magit", "Magmaite", "Malachite", "Marblite",
    "Matter", "Melonite", "Merfarukite", "Meteorite", "Mistvein", "Moltenfrost", "Moon Stone", "Mosasaursit",
    "Mushroomite", "Mythril", "Neurotite", "North Star", "Obsidian", "Oni Mask", "Onite", "Onyx", "Orange Crystal",
    "Platinum", "Poopite", "Prismatic Heart", "Pumice", "Pumpkinite", "Quartz", "Rainbow Crystal", "Rivalite",
    "Rock Seed", "Roosite", "Root Spire", "Royal Boneite", "Ruby", "Ruined Mask", "Ryuseki", "Sakuranite",
    "Sakurite", "Sanctis", "Sand Stone", "Sapphire", "Scheelite", "Sealed Curse", "Seedheart", "Sentira",
    "Shikanite", "Silver", "Singularity", "Slimite", "Snowite", "Star Dust", "Starite", "Stolen Heart", "Stone",
    "Sulfur", "Sun Stone", "Supermassive Black Hole", "Suryafal", "Takenokoishi", "Takiseki", "Tetrinite",
    "Tide Carve", "Tiger's Eye", "Tin", "Titanium", "Topaz", "Tungsten", "Umutite", "Uranium", "Vanegos", "Velchire",
    "Verdantite", "Viridite", "Voidfractal", "Voidstar", "Volcanic Rock", "Volcanic Rock Ore", "Vooite",
    "Water Stone", "Wolfarite", "Wraith", "Yang", "Yeti Heart", "Yin", "Yin-Yang", "Zenstone", "Zephyte",
}

local selectedOres = {}
for _, n in ipairs(CFG.ores) do selectedOres[n] = true end

function Fn.isOreSelected(name)
    if next(selectedOres) == nil then return false end
    if selectedOres[name] then return true end
    local k = Fn.oreNameKey(name)
    for sel in pairs(selectedOres) do
        if Fn.oreNameKey(sel) == k then return true end
    end
    return false
end
function Fn.rockNameKey(n)
    return Fn.cleanOreName(n):lower()
end

-- รายการหินสำรองจาก forgewiki.org/wiki + ReplicatedStorage.Assets.Rocks แยกตามเกาะ
local WIKI_ROCKS = {
    [1] = { "Pebble", "Rock", "Boulder", "Lucky Block" },
    [2] = { "Basalt Rock", "Basalt Core", "Basalt Vein", "Volcanic Rock", "Earth Crystal", "Cyan Crystal",
        "Crimson Crystal", "Violet Crystal", "Light Crystal" },
    [3] = { "Icy Pebble", "Icy Rock", "Icy Boulder", "Small Ice Crystal", "Medium Ice Crystal", "Large Ice Crystal",
        "Iceberg", "Floating Crystal", "Small Red Crystal", "Medium Red Crystal", "Large Red Crystal",
        "Heart Of The Island Crystal" },
    [4] = { "Bamboo Pebble", "Bamboo Rock", "Bamboo Boulder", "Hana Pebble", "Glowy Rock", "Blossom Boulder",
        "Spirit Rock", "Soul Boulder", "Sakura Crystal", "Thunder Core", "Corruption Crystal" },
}

local selectedSkipRocks = {}
for _, n in ipairs(CFG.skipRocks) do selectedSkipRocks[n] = true end
local seenRockNames = {}
function Fn.isSkipRockName(name)
    if selectedSkipRocks[name] then return true end
    local k = Fn.rockNameKey(name)
    for sel in pairs(selectedSkipRocks) do
        if Fn.rockNameKey(sel) == k then return true end
    end
    return false
end
function Fn.skipSummary()
    local n, only = 0, nil
    for k in pairs(selectedSkipRocks) do n = n + 1; only = k end
    if n == 0 then return Fn.L("skipNone") end
    if n == 1 then return only end
    return n .. " " .. Fn.L("kinds")
end
local seenOres = {}
local oreRarity = {}
local listsDirty = false -- true เมื่อมีโซน/แร่/หินใหม่ ให้ UI อัปเดตลิสต์เอง
local SELL_RARITIES = { "Common", "Uncommon", "Rare", "Epic", "Legendary", "Mythic", "Relic", "Exotix", "Divine" }
-- ลำดับความแรร์ (น้อย -> มาก) ใช้เรียง dropdown ของ Sell / Ore / Race: common -> divine
-- ใส่ทั้ง exotic และ exotix เพราะ SELL_RARITIES เดิมสะกด Exotix; rare อยู่หลัง uncommon
local rarityOrderIndex = {
    common = 1, uncommon = 2, rare = 3, epic = 4, legendary = 5,
    mythic = 6, relic = 7, exotic = 8, exotix = 8, divine = 9,
}
function Fn.rarityRankOf(r)
    if type(r) ~= "string" then return 1000 end
    local low = r:lower():gsub("^%s+", ""):gsub("%s+$", "")
    return rarityOrderIndex[low] or 1000
end

-- เรียน rarity ของแร่จาก ReplicatedStorage.Data.Ore (ModuleScript แต่ละตัว)
local oreRarityLearned = false
function Fn.learnOreRarities(force)
    if oreRarityLearned and not force then return end
    local function matchRarity(v)
        if type(v) ~= "string" then return nil end
        local low = v:lower()
        for _, rn in ipairs(SELL_RARITIES) do
            if rn:lower() == low then return rn end
        end
        return nil
    end
    local function scanTable(t, depth)
        if type(t) ~= "table" or depth > 3 then return nil end
        for k, v in pairs(t) do
            if type(k) == "string" and k:lower():find("rarity") then
                local r = matchRarity(v)
                if r then return r end
            end
        end
        for _, v in pairs(t) do
            if type(v) == "table" then
                local r = scanTable(v, depth + 1)
                if r then return r end
            end
        end
        return nil
    end
    local shared = RS:FindFirstChild("Shared")
    local dataFolder = (shared and shared:FindFirstChild("Data")) or RS:FindFirstChild("Data")
    local dataOre = dataFolder and dataFolder:FindFirstChild("Ore")
    if not dataOre then return end
    for _, d in ipairs(dataOre:GetDescendants()) do
        Boot.checkpoint()
        if d:IsA("ModuleScript") then
            local ok, mod = pcall(require, d)
            if ok and type(mod) == "table" then
                local okScan, r = pcall(scanTable, mod, 0)
                if okScan and r then oreRarity[Fn.cleanOreName(d.Name)] = r end
            end
        end
    end
    -- ตั้งธงหลังสแกนจบ: ถ้าโดนยกเลิกกลางทาง (checkpoint) รอบหน้าจะสแกนใหม่ได้
    oreRarityLearned = true
end

function Fn.oreSummary()
    local n, only = 0, nil
    for k in pairs(selectedOres) do n = n + 1; only = k end
    if n == 0 then return Fn.L("oreAll") end
    if n == 1 then return only end
    return n .. " " .. Fn.L("kinds")
end

local IGNORE_ORE_NAMES = { Ore = true, Name = true, Value = true, Type = true, Rarity = true, Amount = true, Count = true,
    Plastic = true, Attachment = true, TrailElectricityBlur = true } -- 3 ตัวหลังเป็นของตกแต่งในหิน ไม่ใช่แร่
local IGNORE_ORE_ATTRS = { Type = true, Rarity = true }

function Fn.readRockOres(rock)
    local names, any = {}, false
    local function add(n)
        if type(n) == "string" then
            local c = Fn.cleanOreName(n)
            if c ~= "" and not IGNORE_ORE_NAMES[c] then
                names[c] = true
                any = true
                if not seenOres[c] then seenOres[c] = true; listsDirty = true end
            end
        end
    end

    local function recordRarity(oreName, rarity)
        if type(oreName) == "string" and oreName ~= "" and type(rarity) == "string" and rarity ~= "" then
            oreRarity[Fn.cleanOreName(oreName)] = rarity
        end
    end

    local function nodeRarity(o)
        for k, v in pairs(o:GetAttributes()) do
            if type(k) == "string" and k:lower() == "rarity" and type(v) == "string" and v ~= "" then return v end
        end
        -- คืนค่าเฉพาะ ValueBase ที่ชื่อ Rarity/RarityValue เท่านั้น กัน StringValue/ObjectValue อื่นถูกเข้าใจว่าเป็น rarity
        if o:IsA("ValueBase") and (o.Name == "Rarity" or o.Name == "RarityValue") then
            local v = o.Value
            if type(v) == "string" and v ~= "" then return v end
            if type(v) == "number" then return tostring(v) end
        end
        return nil
    end

    local function addAttrs(o)
        for k, v in pairs(o:GetAttributes()) do
            if type(v) == "string" and not IGNORE_ORE_ATTRS[k] then add(v) end
        end
    end

    local function fromValue(o)
        if o:IsA("StringValue") then add(o.Value); return true end
        if o:IsA("ObjectValue") and o.Value then add(o.Value.Name); return true end
        if (o:IsA("TextLabel") or o:IsA("TextButton")) and o.Text ~= "" then
            add(o.Text)
            return true
        end
        return false
    end

    -- 1) เช็ก Attribute บนตัวหินเองก่อน
    local rockOreAttr = rock:GetAttribute("Ore") or rock:GetAttribute("OreName")
    if type(rockOreAttr) == "string" then add(rockOreAttr) end

    -- 2) หา Instance ชื่อ "Ore" ทั้งหมดใต้หิน
    local oreObjs = {}
    for _, d in ipairs(rock:GetDescendants()) do
        if d.Name == "Ore" then table.insert(oreObjs, d) end
    end

    -- ชื่อแร่จริงอยู่ใน attribute "Ore" ของ Model ชื่อ "Ore" (หินก้อนนึงมีได้หลายอัน)
    -- ถ้าเจอ ใช้แค่นี้เลย ไม่ไปกวาดอย่างอื่นข้างใน (เคยได้ของมั่ว เช่น Plastic จาก @GfxOrigMaterial)
    for _, obj in ipairs(oreObjs) do add(obj:GetAttribute("Ore")) end
    if any then return names end

    local function walk(o, parentRarity)
        local hereRarity = parentRarity or nodeRarity(o)
        for _, c in ipairs(o:GetChildren()) do
            local cr = nodeRarity(c) or hereRarity
            addAttrs(c)
            if fromValue(c) then
                local oreNm = nil
                if c:IsA("StringValue") then oreNm = c.Value
                elseif c:IsA("ObjectValue") and c.Value then oreNm = c.Value.Name
                elseif c:IsA("TextLabel") or c:IsA("TextButton") then oreNm = c.Text end
                if oreNm and cr then recordRarity(oreNm, cr) end
            elseif c:IsA("ValueBase") then
                if cr and c.Name ~= "Rarity" and c.Name ~= "RarityValue" and not IGNORE_ORE_NAMES[c.Name] then
                    recordRarity(c.Name, cr)
                end
            elseif not c:IsA("BasePart") and not c:IsA("JointInstance") and not IGNORE_ORE_NAMES[c.Name] then
                add(c.Name)
                if cr then recordRarity(c.Name, cr) end
            end
            walk(c, cr)
        end
    end

    for _, obj in ipairs(oreObjs) do
        addAttrs(obj)
        fromValue(obj)
        local rootRarity = nodeRarity(obj)
        if rootRarity then
            for _, c in ipairs(obj:GetChildren()) do
                if not c:IsA("BasePart") and not c:IsA("JointInstance") and not IGNORE_ORE_NAMES[c.Name] and not c:IsA("ValueBase") then
                    recordRarity(c.Name, rootRarity)
                end
                if c:IsA("StringValue") then recordRarity(c.Value, rootRarity) end
                if c:IsA("ObjectValue") and c.Value then recordRarity(c.Value.Name, rootRarity) end
            end
        end
        walk(obj)
    end

    if not any then return nil end
    return names
end

-- ดักจับ Ore และหินที่โผล่ใน workspace (ทั้งที่เราขุดและคนอื่นขุด) เก็บเข้า seenOres / seenRockNames อัตโนมัติ
oreWatchConn = workspace.DescendantAdded:Connect(function(d)
    if not alive then return end
    local rocksRoot = workspace:FindFirstChild("Rocks")
    local cometRoot = workspace:FindFirstChild("CometRocks")
    local inRocks = rocksRoot and d:IsDescendantOf(rocksRoot)
    local inComet = cometRoot and d:IsDescendantOf(cometRoot)
    if not inRocks and not inComet then return end

    if d.Name == "Ore" then
        task.delay(0.05, function()
            if alive and d.Parent then
                Fn.readRockOres(d.Parent)
            end
        end)
    elseif (d:IsA("Model") or d:IsA("BasePart")) and inRocks and d.Name ~= "Ore" then
        if d.Name ~= "" and not seenRockNames[d.Name] then seenRockNames[d.Name] = true; listsDirty = true end
    elseif (d:IsA("Model") or d:IsA("BasePart")) and inComet then
        if d.Name ~= "" and not seenRockNames[d.Name] then seenRockNames[d.Name] = true; listsDirty = true end
    end
end)

function Fn.oreDecision(rock)
    local ores = Fn.readRockOres(rock)
    local list, text = {}, ""
    if ores then
        for n in pairs(ores) do
            local c = Fn.cleanOreName(n)
            table.insert(list, c)
        end
        table.sort(list)
        text = table.concat(list, ", ")
    end
    -- ลิสต์หิน = หินที่ต้องเช็คแร่ / ก้อนที่ไม่ได้ติ๊กขุดปกติ (ไม่ติ๊กเลย = เช็คแร่ทุกก้อน)
    if next(selectedSkipRocks) ~= nil and not Fn.isSkipRockName(rock.Name) then return "keep", text end
    if not ores then return "unknown", "" end
    if next(selectedOres) == nil then return "keep", text end
    for _, n in ipairs(list) do if Fn.isOreSelected(n) then return "keep", text end end
    print(("[ForgeMS][SkipRock] ore-skip rock=%s ores=%s"):format(tostring(rock.Name), text))
    return "skip", text
end

-- ===== จุดคริของหิน / the rock's critical spot =====
function Fn.readCritPos(rock)
    local obj = rock:FindFirstChild("RockCritical") or rock:FindFirstChild("RockCritical", true)
    if not obj then return nil end
    if obj:IsA("BasePart") then return obj.Position end
    if obj:IsA("Attachment") then return obj.WorldPosition end
    if obj:IsA("Model") then
        local ok, piv = pcall(function() return obj:GetPivot() end)
        if ok and piv then return piv.Position end
        return nil
    end
    local part = obj:FindFirstChildWhichIsA("BasePart", true)
    if part then return part.Position end
    local att = obj:FindFirstChildWhichIsA("Attachment", true)
    if att then return att.WorldPosition end
    return nil
end

function Fn.critStandPoint(rock, cpos)
    local center
    if rock:IsA("Model") then center = rock:GetPivot().Position
    elseif rock:IsA("BasePart") then center = rock.Position end
    local out = Vector3.new(0, 0, 0)
    if center then out = Vector3.new(cpos.X - center.X, 0, cpos.Z - center.Z) end
    if out.Magnitude < 0.5 then
        out = Vector3.new(0, 0, 1)
    end
    return Vector3.new(cpos.X, cpos.Y + CFG.critHeight, cpos.Z) + out.Unit * CFG.critDistance
end

-- อ่านรายชื่อจาก Grid ในหน้า Index (prefix = "Ores:" หรือ "Rocks:")
-- เลือกเฉพาะ Grid ของเกาะที่อยู่ใน workspace.Rocks ตอนนี้ ถ้าเทียบชื่อไม่เจอสักอัน จะอ่านทุก Grid แทน
-- (เดิมถ้าชื่อโซนไม่ตรงตารางด้านบน ลิสต์จะว่างเปล่า)
function Fn.loadWorldIndexItems(prefix, targetSet)
    local list = Fn.indexListFolder()
    if not list then return end
    local function acceptName(raw)
        local c = Fn.cleanOreName(raw)
        if c ~= "" and not IGNORE_ORE_NAMES[c] and not targetSet[c] then
            targetSet[c] = true
            listsDirty = true
        end
    end
    -- อ่านทุก Grid ของ prefix นั้น (ทุกเกาะ/ทุกโซน) ไม่ตัดเหลือแค่เกาะปัจจุบัน เพื่อให้รายการครบ
    for _, g in ipairs(list:GetChildren()) do
        local gname = g.Name
        if gname:sub(1, #prefix) == prefix then
            for _, b in ipairs(g:GetDescendants()) do
                Boot.checkpoint()
                if b:IsA("TextButton") then
                    local nm = Fn.cleanOreName(b.Name)
                    if nm == "" or nm == "Button" or nm == "TextButton" or nm == "Frame" or nm:match("^%d+$") then
                        local lbl = b:FindFirstChildWhichIsA("TextLabel", true)
                        if lbl then nm = Fn.cleanOreName(lbl.Text) end
                    end
                    acceptName(nm)
                end
            end
        end
    end
end

-- โหลดหน้า Index เองโดยไม่ต้องเปิดดู: รอเมนูสร้างเสร็จ -> กดแท็บ Ores / Rocks ให้ -> อ่านรายชื่อ
-- เรียกซ้ำได้ (มี cooldown 15 วิ) ตอนเริ่มสคริปต์ / กดเริ่มขุด / เปิดหรือรีเฟรชลิสต์แร่และหิน
-- ต้องมี firesignal หรือ getconnections ใน executor ถึงจะกดแท็บให้ได้ ถ้าไม่มีจะอ่านได้แค่ที่เกมโหลดไว้แล้ว
local indexLoading, lastIndexLoad = false, -math.huge
function Fn.autoLoadIndex()
    if indexLoading or os.clock() - lastIndexLoad < 15 then return end
    indexLoading = true
    lastIndexLoad = os.clock()
    task.spawn(function()
        local list
        for _ = 1, 40 do -- รอเมนูสร้างเสร็จสูงสุด ~20 วิ
            list = Fn.indexListFolder()
            if list or not alive then break end
            task.wait(0.5)
        end
        if list and alive then
            local function sync()
                -- กัน loadWorldIndexItems error แล้ว indexLoading ค้าง true ตลอด (โหลด index ไม่ได้อีกเลย)
                local okS, errS = pcall(function()
                    Fn.loadWorldIndexItems("Ores:", seenOres)
                    Fn.loadWorldIndexItems("Rocks:", seenRockNames)
                end)
                if not okS then print("[ForgeMS][Index] sync error: " .. tostring(errS)) end
            end
            sync()

            local tabs = list.Parent and list.Parent:FindFirstChild("Tabs")
            local function press(btn)
                if not (btn and btn:IsA("GuiButton")) then return end
                if firesignal then
                    pcall(firesignal, btn.MouseButton1Click)
                elseif getconnections then
                    pcall(function()
                        for _, c in ipairs(getconnections(btn.MouseButton1Click)) do (c :: any):Fire() end
                    end)
                end
                task.wait(0.4) -- ให้ Grid สร้างเสร็จก่อนอ่าน
                sync()
            end
            press(tabs and tabs:FindFirstChild("Ores") and tabs.Ores:FindFirstChild("Ores"))
            press(tabs and tabs:FindFirstChild("Rocks") and tabs.Rocks:FindFirstChild("Rocks"))

            if not indexWatchConn then
                indexWatchConn = list.ChildAdded:Connect(function(c)
                    if not alive then return end
                    if c.Name:match("^Ores:.*Grid$") or c.Name:match("^Rocks:.*Grid$") then
                        task.delay(0.1, function()
                            if alive then sync() end
                        end)
                    end
                end)
            end
        end
        indexLoading = false
    end)
end
Fn.autoLoadIndex()

function Fn.collectRockNames()
    Fn.autoLoadIndex()
    local function add(n) if type(n) == "string" and n ~= "" then seenRockNames[n] = true end end
    Fn.loadWorldIndexItems("Rocks:", seenRockNames)
    for _, r in ipairs(rockCache) do add(r.Name) end
    local cometRoot = workspace:FindFirstChild("CometRocks")
    if cometRoot then
        for _, d in ipairs(cometRoot:GetDescendants()) do
            if d:IsA("Model") or d:IsA("BasePart") then add(d.Name) end
        end
    end
    local rocksRoot = workspace:FindFirstChild("Rocks")
    if rocksRoot then
        for _, area in ipairs(rocksRoot:GetChildren()) do
            for _, spawnLoc in ipairs(area:GetChildren()) do
                for _, rock in ipairs(spawnLoc:GetChildren()) do add(rock.Name) end
            end
        end
    end
end

function Fn.scanRocks()
    if os.clock() - lastScan < CFG.scanInterval then return end
    lastScan = os.clock()
    rockCache = {}
    local cometRoot = workspace:FindFirstChild("CometRocks")
    if cometRoot then
        local function addCometDescendants(node)
            for _, c in ipairs(node:GetChildren()) do
                if c:IsA("Model") or c:IsA("BasePart") then
                    table.insert(rockCache, c)
                end
                addCometDescendants(c)
            end
        end
        addCometDescendants(cometRoot)
    end
    local rocksRoot = workspace:FindFirstChild("Rocks")
    if not rocksRoot then return end
    for _, area in ipairs(rocksRoot:GetChildren()) do
        if Fn.areaAllowed(area.Name) then
            for _, spawnLoc in ipairs(area:GetChildren()) do
                for _, rock in ipairs(spawnLoc:GetChildren()) do
                    if rock:IsA("Model") or rock:IsA("BasePart") then
                        table.insert(rockCache, rock)
                    end
                end
            end
        end
    end
end

local bootOresCollected = false
function Fn.collectOres()
    if Boot.loading and bootOresCollected then return end
    Fn.autoLoadIndex()
    Fn.learnOreRarities()
    -- รายชื่อแร่ทั้งหมดจาก ReplicatedStorage.Shared.Data.Ore (สำรองถ้าอ่านหน้า Index ไม่ได้)
    local shared = RS:FindFirstChild("Shared")
    local dataFolder = (shared and shared:FindFirstChild("Data")) or RS:FindFirstChild("Data")
    local dataOre = dataFolder and dataFolder:FindFirstChild("Ore")
    if dataOre then
        for _, d in ipairs(dataOre:GetDescendants()) do
            if (d:IsA("ModuleScript") or d:IsA("StringValue")) and d.Name ~= "" and not IGNORE_ORE_NAMES[d.Name] then
                if not seenOres[d.Name] then seenOres[d.Name] = true; listsDirty = true end
            end
        end
    end
    Fn.loadWorldIndexItems("Ores:", seenOres)
    -- สแกนหินทุกโซน (ไม่กรองโซนที่เลือก) เพื่อเก็บชื่อแร่จากหินจริงให้ครบ
    local rocksRoot = workspace:FindFirstChild("Rocks")
    if rocksRoot then
        for _, area in ipairs(rocksRoot:GetChildren()) do
            for _, spawnLoc in ipairs(area:GetChildren()) do
                for _, rock in ipairs(spawnLoc:GetChildren()) do
                    if rock:IsA("Model") or rock:IsA("BasePart") then
                        Fn.readRockOres(rock)
                        Boot.checkpoint()
                    end
                end
            end
        end
    end
    lastScan = 0 -- บังคับสแกนใหม่ทันทีเมื่อเปิด/รีเฟรชรายการแร่
    Fn.scanRocks()
    for _, rock in ipairs(rockCache) do Fn.readRockOres(rock); Boot.checkpoint() end
    bootOresCollected = true
end

-- จำรายการแร่ของหินสั้นๆ 1.5 วิ: findRock ถูกเรียกบ่อยและวนหินทุกก้อน
local rockOresCache = setmetatable({}, { __mode = "k" })
function Fn.rockOresCached(r)
    local now = Fn.wallNow()
    local c = rockOresCache[r]
    if c and now - c.at < 1.5 then return c.data end
    local data = Fn.readRockOres(r)
    rockOresCache[r] = { at = now, data = data }
    return data
end

function Fn.findRock()
    local root = hrp()
    if not root then return nil end
    local best, bestDist = nil, math.huge
    for _, r in ipairs(rockCache) do
        if not seenRockNames[r.Name] then seenRockNames[r.Name] = true; listsDirty = true end
        if r:IsDescendantOf(workspace) and Fn.skipExpired(r) then
            local hp = readRockHP and readRockHP(r)
            if hp ~= nil and hp <= 0 then
                Fn.markSkip(r, 30)
            else
                local p = Fn.rockPart(r)
                if p then
                    local d = (p.Position - root.Position).Magnitude
                    -- หินที่แร่โผล่แล้วและมีแร่ที่เลือก ให้ไปก่อนก้อนอื่น ถึงจะอยู่ไกลกว่า
                    if next(selectedOres) ~= nil then
                        for n in pairs(Fn.rockOresCached(r) or {}) do
                            if Fn.isOreSelected(n) then d = d - 1000000; break end
                        end
                    end
                    if d < bestDist then
                        best, bestDist = r, d
                    end
                end
            end
        end
    end
    return best
end

------------------------------------------------------------
-- 5b) มอนสเตอร์ใน workspace.Living
------------------------------------------------------------
local selectedMobs = {}
for _, n in ipairs(CFG.monsters) do selectedMobs[n] = true end

-- รายการมอนสำรองจาก forgewiki.org/wiki/Enemies ใช้เลือกล่วงหน้าได้แม้ยังไม่เจอมอนในแผนที่
local WIKI_MOBS = {
    "Zombie", "Delver Zombie", "Elite Zombie", "Brute Zombie", "Bomber", "Skeleton Rogue", "Axe Skeleton",
    "Deathaxe Skeleton", "Elite Rogue Skeleton", "Elite Deathaxe Skeleton", "Blight Pyromancer", "Reaper", "Slime",
    "Blazing Slime", "Crystal Spider", "Diamond Spider", "Prismarine Spider", "Common Orc", "Elite Orc", "Yeti",
    "Crystal Golem", "Golem", "Mini Demonic Spider", "Demonic Spider", "Demonic Queen Spider", "Skeleton Pirate",
    "Cthulhu", "Mountain Ape", "Savage Ape", "Samurai Ape", "Monk Panda", "Brute Oni", "Frostburn Oni",
    "Warlord Oni", "Hellflame Oni", "Asura's Incarnate", "Pale Oni", "Spirit Golem", "HellBringer",
}

-- ตัดเลขท้ายชื่อ (และช่องว่าง/_/- ที่ติดเลข) ให้ a1 a2 a3 a4 กลายเป็น "a" ตัวเดียว
-- ถ้าตัดแล้วว่าง (ชื่อเป็นเลขล้วน) ใช้ชื่อเดิม
function Fn.mobBaseName(name)
    local base = name:gsub("[%s_%-]*%d+$", "")
    if base == "" then return name end
    return base
end

-- โซนของโหมดตีมอน: ใช้ชื่อโซนเดียวกับโหมดขุด (ชื่อลูกของ workspace.Rocks)
-- เกมไม่ได้บอกว่ามอนอยู่โซนไหน เลยเช็คจากระยะถึงหินของโซนที่เลือก (CFG.mobZoneRange)
local selectedMobAreas = {}
local mobZonePts, mobZonePtsAt, mobZoneSig = {}, -math.huge, nil
function Fn.mobZoneSignature()
    local keys = {}
    for k in pairs(selectedMobAreas) do keys[#keys + 1] = k end
    table.sort(keys)
    return table.concat(keys, "|")
end
function Fn.mobZonePoints()
    local sig = Fn.mobZoneSignature()
    -- แคช 10 วิ แต่เปลี่ยนโซนที่เลือกเมื่อไรให้สแกนใหม่ทันที (เดิมรอครบ 10 วิ)
    if sig == mobZoneSig and os.clock() - mobZonePtsAt < 10 then return mobZonePts end
    mobZoneSig = sig
    mobZonePtsAt = os.clock()
    mobZonePts = {}
    local rocksRoot = workspace:FindFirstChild("Rocks")
    if rocksRoot then
        for _, area in ipairs(rocksRoot:GetChildren()) do
            if selectedMobAreas[area.Name] then
                for _, spawnLoc in ipairs(area:GetChildren()) do
                    for _, rock in ipairs(spawnLoc:GetChildren()) do
                        local p = Fn.rockPart(rock)
                        if p then table.insert(mobZonePts, p.Position) end
                    end
                end
            end
        end
    end
    return mobZonePts
end

function Fn.inMobZone(part)
    if next(selectedMobAreas) == nil then return true end -- ไม่เลือกโซน = ทุกโซน
    local pos = part.Position
    for _, p in ipairs(Fn.mobZonePoints()) do
        if (p - pos).Magnitude <= CFG.mobZoneRange then return true end
    end
    return false
end

function Fn.mobZoneSummary()
    local n, only = 0, nil
    for k in pairs(selectedMobAreas) do n = n + 1; only = k end
    if n == 0 then return Fn.L("zoneAll") end
    if n == 1 then return only end
    return n .. " " .. Fn.L("zones")
end

function Fn.mobAllowed(name)
    return next(selectedMobs) == nil or selectedMobs[name] == true
end

function Fn.mobSummary()
    local n, only = 0, nil
    for k in pairs(selectedMobs) do n = n + 1; only = k end
    if n == 0 then return Fn.L("mobAll") end
    if n == 1 then return only end
    return n .. " " .. Fn.L("kinds")
end

function Fn.monsterPart(m)
    if m:IsA("BasePart") then return m end
    local hrpPart = m:FindFirstChild("HumanoidRootPart")
    if hrpPart and hrpPart:IsA("BasePart") then return hrpPart end
    if m:IsA("Model") and m.PrimaryPart then return m.PrimaryPart end
    return m:FindFirstChildWhichIsA("BasePart", true)
end

function Fn.monsterAlive(m)
    if not m:IsDescendantOf(workspace) then return false end
    local hum = m:FindFirstChildOfClass("Humanoid")
    if hum and hum.Health <= 0 then return false end
    return Fn.monsterPart(m) ~= nil
end

function Fn.playerNameSet()
    local s = {}
    for _, p in ipairs(Players:GetPlayers()) do s[p.Name] = true end
    return s
end

local function isMonster(m, playerNames)
    return (m:IsA("Model") or m:IsA("BasePart"))
        and m.Name ~= "DPS Dummy"
        and not (playerNames and playerNames[m.Name])
        and Players:GetPlayerFromCharacter(m) == nil
        and Fn.monsterAlive(m)
end

function Fn.groupMonsters()
    local groups = {}
    local living = workspace:FindFirstChild("Living")
    if not living then return groups end
    local playerNames = Fn.playerNameSet()
    for _, m in ipairs(living:GetChildren()) do
        if isMonster(m, playerNames) then
            local key = Fn.mobBaseName(m.Name) -- a1 a2 a3 -> a
            local g = groups[key]
            if not g then g = {}; groups[key] = g end
            table.insert(g, m)
        end
    end
    return groups
end

local mobCache, lastMobScan = {}, 0
function Fn.scanMonsters()
    if os.clock() - lastMobScan < CFG.monsterScanInterval then return end
    lastMobScan = os.clock()
    mobCache = Fn.groupMonsters()
end

function Fn.findMonster()
    local root = hrp()
    if not root then return nil end
    local best, bestDist = nil, math.huge
    for name, list in pairs(mobCache) do
        if Fn.mobAllowed(name) then
            for _, m in ipairs(list) do
                if Fn.monsterAlive(m) and (skipped[m] or 0) < os.clock() then
                    local part = Fn.monsterPart(m)
                    if part and Fn.inMobZone(part) then
                        local d = (part.Position - root.Position).Magnitude
                        if d < bestDist then best, bestDist = m, d end
                    end
                end
            end
        end
    end
    return best
end

function Fn.findNearbyMonster()
    if not CFG.monsterInterrupt then return nil end
    local root = hrp()
    if not root then return nil end
    local living = workspace:FindFirstChild("Living")
    if not living then return nil end
    local playerNames = Fn.playerNameSet()
    local best, bestDist = nil, CFG.monsterRange
    for _, m in ipairs(living:GetChildren()) do
        if isMonster(m, playerNames) and (skipped[m] or 0) < os.clock() then
            local part = Fn.monsterPart(m)
            if part then
                local d = (part.Position - root.Position).Magnitude
                if d < bestDist then best, bestDist = m, d end
            end
        end
    end
    return best
end

Addons.gameUi = (function()
    local okVIM, VIM = pcall(function() return game:GetService("VirtualInputManager") end)
    if not okVIM then VIM = nil end

    local function guiShown(obj)
        if not obj or not obj.Parent then return false end
        local cur = obj
        while cur do
            if cur:IsA("LayerCollector") then
                if cur.Enabled == false then return false end
                break
            end
            if cur:IsA("GuiObject") then
                if cur.Visible == false then return false end
                if cur.AbsoluteSize.X <= 0 or cur.AbsoluteSize.Y <= 0 then return false end
            end
            cur = cur.Parent
        end
        return obj:IsDescendantOf(game)
    end

    local function findClickableButton(obj)
        if not obj then return nil end
        if obj:IsA("GuiButton") then return obj end
        local up = obj.Parent
        for _ = 1, 4 do
            if not up then break end
            if up:IsA("GuiButton") then return up end
            up = up.Parent
        end
        for _, child in ipairs(obj:GetDescendants()) do
            if child:IsA("GuiButton") then return child end
        end
        return nil
    end

    local function guiSignalClick(obj)
        local btn = findClickableButton(obj)
        if not btn or not btn.Parent then return false end
        local inspected = false
        if type(getconnections) == "function" then
            for _, signal in ipairs({ btn.MouseButton1Click, btn.Activated }) do
                local ok, connections = pcall(getconnections, signal)
                if ok and type(connections) == "table" then
                    inspected = true
                    if #connections > 0 then
                        if type(firesignal) == "function" and pcall(firesignal, signal) then return true end
                        local fired = false
                        for _, connection in ipairs(connections) do
                            local okFire, sent = pcall(function()
                                if type(connection.Fire) ~= "function" then return false end
                                connection:Fire()
                                return true
                            end)
                            if okFire and sent then fired = true end
                        end
                        if fired then return true end
                    end
                end
            end
            if inspected then return false end
        end
        if type(firesignal) == "function" then
            local click = pcall(firesignal, btn.MouseButton1Click)
            local activated = pcall(firesignal, btn.Activated)
            return click or activated
        end
        return false
    end

    local function guiClick(obj, signalOnly)
        local btn = findClickableButton(obj)
        if not btn or not btn.Parent then return false end
        if not signalOnly and VIM and guiShown(btn) then
            local pos, size = btn.AbsolutePosition, btn.AbsoluteSize
            if size.X > 0 and size.Y > 0 then
                local x, y = math.floor(pos.X + size.X / 2), math.floor(pos.Y + size.Y / 2)
                local down = pcall(function() VIM:SendMouseButtonEvent(x, y, 0, true, game, 0) end)
                if down then
                    task.wait(0.05)
                    local up = pcall(function() VIM:SendMouseButtonEvent(x, y, 0, false, game, 0) end)
                    return up
                end
            end
        end
        return guiSignalClick(btn)
    end

    return { guiShown = guiShown, findClickableButton = findClickableButton, guiSignalClick = guiSignalClick, guiClick = guiClick }
end)()

-- กดสกิล Z / X ตอนตีมอน (ปุ่มใน PlayerGui.SkillKeybinds: SkillA = Z, SkillB = X)
local skillNextAt = {}
local invokeWithTimeout
function Fn.findSkillButton(key, skillName)
    local pg = lp:FindFirstChildOfClass("PlayerGui")
    if not pg then return nil end
    -- path จริงของเกม: PlayerGui.Main.Screen.SkillKeybinds.SkillA / SkillB (TextButton)
    local mainGui = pg:FindFirstChild("Main")
    local screen = mainGui and mainGui:FindFirstChild("Screen")
    local exactKb = screen and screen:FindFirstChild("SkillKeybinds")
    local exactBtn = exactKb and exactKb:FindFirstChild(skillName)
    if exactBtn and exactBtn:IsA("GuiButton") then return exactBtn end
    local kb = pg:FindFirstChild("SkillKeybinds", true)
    local btn = kb and kb:FindFirstChild(skillName, true)
    if not (btn and btn:IsA("GuiButton")) then
        btn = pg:FindFirstChild(skillName, true)
    end
    if btn and btn:IsA("GuiButton") then return btn end
    -- สำรอง: หาปุ่มที่มีตัวอักษรคีย์ Z/X อยู่ในปุ่ม
    local roots = {}
    if kb then roots[#roots + 1] = kb end
    roots[#roots + 1] = pg
    for _, root in ipairs(roots) do
        if root then
            for _, d in ipairs(root:GetDescendants()) do
                if d:IsA("GuiButton") then
                    if d:IsA("TextButton") and d.Text ~= "" and d.Text:upper() == key then return d end
                    for _, c in ipairs(d:GetDescendants()) do
                        if (c:IsA("TextLabel") or c:IsA("TextButton")) and c.Text ~= "" and c.Text:upper() == key then
                            return d
                        end
                    end
                end
            end
        end
    end
    return nil
end

function Fn.clickSkillButton(btn)
    if Addons.gameUi.guiSignalClick(btn) then return true end
    return Addons.gameUi.guiClick(btn)
end

function Fn.sendSkillKey(key)
    local keyCode = Enum.KeyCode[key]
    if not keyCode then return false end
    local okV, VIM = pcall(function() return game:GetService("VirtualInputManager") end)
    if okV and VIM then
        local ok = pcall(function() VIM:SendKeyEvent(true, keyCode, false, game) end)
        if ok then
            task.delay(0.08, function()
                pcall(function() VIM:SendKeyEvent(false, keyCode, false, game) end)
            end)
            return true
        end
    end
    if type(keypress) == "function" then
        local ok = pcall(keypress, keyCode.Value)
        if ok then
            if type(keyrelease) == "function" then
                task.delay(0.08, function() pcall(keyrelease, keyCode.Value) end)
            end
            return true
        end
    end
    return false
end

function Fn.skillUse(key, skillName, cd)
    cd = cd or 6
    local now = os.clock()
    if now < (skillNextAt[key] or 0) then return false end
    skillNextAt[key] = now + cd
    local sent = Fn.clickSkillButton(Fn.findSkillButton(key, skillName))
    if not sent then sent = Fn.sendSkillKey(key) end
    if not sent then skillNextAt[key] = 0 end
    return sent
end

local combatAttack
function Fn.attackMonster(m)
    setStatus(Fn.L("attacking") .. m.Name)
    local _, timedOut = combatAttack(function() return Fn.monsterPart(m) end, {
        isAlive = function() return Fn.monsterAlive(m) end,
        shouldContinue = function() return CFG.mining end,
        pause = Fn.addonBusy,
        keepHover = true,
        timeout = CFG.monsterTimeout,
    })
    if timedOut and Fn.monsterAlive(m) then skipped[m] = os.clock() + 30 end
end

-- ตีเป้าหมายด้วยวิธีเดียวกับ Auto Farm (ใช้กับ addon เช่น Frostbound):
-- tween เข้าจุดยืนด้านที่เลือก (attackSide/Offset) พร้อมหันหน้าล็อก yaw และยิง ToolActivated + skill ระหว่าง tween
-- partFn() = คืน BasePart จุดกึ่งกลางเป้า (nil = หยุด), opts = { isAlive, shouldContinue, pause, keepHover, timeout, toolArg, skills }
combatAttack = function(partFn, opts)
    opts = opts or {}
    local isAlive = opts.isAlive or function() return true end
    local shouldContinue = opts.shouldContinue or function() return CFG.mining end
    local timeout = opts.timeout or CFG.monsterTimeout
    local toolArg = opts.toolArg or CFG.weaponArg
    local useSkills = opts.skills ~= false
    local p0 = partFn()
    if not p0 then return false end
    Fn.startHover()
    if not hoverCF then return false end
    combatActive = opts.pause == nil
    local faceDir
    do
        local x, z = CFG.attackOffsetX or 0, CFG.attackOffsetZ or 0
        if (x * x + z * z) >= 0.25 then
            faceDir = Vector3.new(-x, 0, -z).Unit
        else
            local d = p0.Position - hoverCF.Position
            d = Vector3.new(d.X, 0, d.Z)
            if d.Magnitude < 0.5 then
                local f = hoverCF.LookVector
                d = Vector3.new(f.X, 0, f.Z)
            end
            if d.Magnitude < 0.05 then d = Vector3.new(0, 0, -1) end
            faceDir = d.Unit
        end
    end
    local faceFar = hoverCF.Position + faceDir * 10000
    critFn = function()
        if not hoverCF or not isAlive() then return nil end
        local part = partFn()
        if not part then return nil end
        local goal = Fn.attackStandPoint(part.Position, hoverCF.Position)
        return goal, faceFar, Fn.attackPitchDeg()
    end
    attackFaceUntil = os.clock() + 0.5
    local hitting = true
    task.spawn(function()
        pcall(function()
            while hitting and alive and shouldContinue() do
                if opts.pause and opts.pause() then
                    RunService.Heartbeat:Wait()
                else
                    local remote = Fn.getRemote("ToolService", "ToolActivated")
                    if remote then invokeWithTimeout(remote, CFG.hitTimeout, toolArg) end
                    if useSkills then
                        Fn.skillUse("Z", "SkillA")
                        Fn.skillUse("X", "SkillB")
                    end
                    task.wait(CFG.hitDelay)
                end
            end
        end)
        hitting = false
    end)
    local t0 = os.clock()
    pcall(function()
        while alive and shouldContinue() and hoverCF and isAlive() and os.clock() - t0 < timeout do
            if opts.pause and opts.pause() then t0 = os.clock() end
            attackFaceUntil = os.clock() + 0.5
            Fn.markProgress()
            RunService.Heartbeat:Wait()
        end
    end)
    local timedOut = isAlive() and os.clock() - t0 >= timeout - 0.5
    hitting = false
    combatActive = false
    critFn = nil
    attackFaceUntil = 0
    if not opts.keepHover then Fn.releaseHover() end
    return not isAlive(), timedOut
end

------------------------------------------------------------
-- 6) ตี + ขาย / hit + sell
------------------------------------------------------------
-- เรียก remote แบบมีเวลาหมด: ถ้าเซิร์ฟเวอร์ไม่ตอบ ลูปหลักจะไม่ค้างตลอดไป (เดิม InvokeServer รอไม่จำกัด)
-- คืนค่า ok, ผลลัพธ์ (ถ้าหมดเวลาได้ false, "timeout")
invokeWithTimeout = function(remote, timeout, ...)
    local args = table.pack(...)
    if remote:IsA("RemoteEvent") then
        return pcall(function()
            remote:FireServer(table.unpack(args, 1, args.n))
            return true
        end)
    end
    local done, ok, res = false, false, nil
    local thread = task.spawn(function()
        ok, res = pcall(function() return remote:InvokeServer(table.unpack(args, 1, args.n)) end)
        done = true
    end)
    local t0 = os.clock()
    while not done and alive and os.clock() - t0 < timeout do
        RunService.Heartbeat:Wait()
    end
    if not done then
        pcall(task.cancel, thread)
        return false, "timeout"
    end
    return ok, res
end

local doHitBackoffUntil = 0
function Fn.doHit()
    if os.clock() < doHitBackoffUntil then return end -- หลัง remote error/timeout พัก 1 วิ ไม่สแปมยิงต่อ
    local remote = Fn.getRemote("ToolService", "ToolActivated")
    if not remote then return end
    local ok = invokeWithTimeout(remote, CFG.hitTimeout, CFG.mineArg)
    if not ok then doHitBackoffUntil = os.clock() + 1 end
end

function readRockHP(rock)
    local obj = rock:FindFirstChild("infoFrame")
    obj = obj and obj:FindFirstChild("Frame")
    obj = obj and obj:FindFirstChild("rockHP")
    if not obj then return nil end
    if obj:IsA("ValueBase") then
        return tonumber(obj.Value)
    end
    local ok, text = pcall(function() return obj.Text end)
    if not ok or type(text) ~= "string" then return nil end
    local cleaned = (text:gsub(",", ""))
    return tonumber(cleaned:match("%d+%.?%d*"))
end

local MINE_REACH = 12 -- ระยะห่างสูงสุดจากจุดยืนตี (studs): เกินกว่านี้ถือว่าหลุดระยะ ต้องเข้าใกล้ใหม่ก่อนยิง
function Fn.mineRock(rock, tool)
    setStatus(Fn.L("mining") .. rock.Name)
    abortRock = false
    Fn.markProgress()

    local hp0 = readRockHP(rock)
    if hp0 and hp0 <= 0 then
        Fn.markSkip(rock, 30)
        return true
    end
    if hp0 and CFG.skipHPAbove > 0 and hp0 > CFG.skipHPAbove then
        Fn.markSkip(rock, 60)
        return false
    end

    local function skipForSeconds(sec, reason, txt)
        print(("[ForgeMS][SkipRock] skip-for %ds rock=%s reason=%s ores=%s"):format(sec, tostring(rock.Name), reason, tostring(txt or "")))
        Fn.markSkip(rock, sec)
    end
    local decision: string, oreText = Fn.oreDecision(rock)
    if decision == "skip" then
        skipForSeconds(CFG.oreSkipSeconds, "decision", oreText)
        return false
    end

    -- ไว้เช็คว่ากำลังจะบินไปหินอะไร และลิสต์ข้ามตอนนี้มีอะไร
    local skipNames = {}
    for name in pairs(selectedSkipRocks) do table.insert(skipNames, ("%q"):format(name)) end
    print(("[ForgeMS][Target] rock=%q skiplist=%s"):format(rock.Name, table.concat(skipNames, ", ")))

    local useCrit, arrived = false, false
    local arriveDeadline = os.clock() + 30
    -- จุดกึ่งกลางหิน (model เช่น "Medium Red Crystal") + จุดยืนตามด้าน top/side/bottom + offset studs XYZ
    local function rockGoal()
        local c = Fn.rockCenterPos(rock)
        if not c then return nil, nil end
        return Fn.attackStandPoint(c, hoverCF and hoverCF.Position), c
    end
    -- หันทั้งตัวไปที่จุดกึ่งกลางหิน (aim) พร้อม tween ไปจุดยืน/จุดตี
    local function rockAimFn()
        return function()
            local goal, c = rockGoal()
            if not goal then return nil end
            return goal, c, "aim"
        end
    end
    local function moveToRock()
        local rp = Fn.rockPart(rock)
        if not rp then return false end
        local goal = rockGoal()
        return Fn.moveTo(rp, goal)
    end
    local function enableCrit()
        useCrit, arrived = true, false
        Fn.startHover()
        -- เวลารอบินไปถึงจุดยืน คิดจากระยะจริง / ความเร็วบิน
        local _, goal0 = rockGoal()
        arriveDeadline = os.clock() + (goal0 and Fn.tweenTimeout(hoverCF and hoverCF.Position, goal0, 10) or 10)
        critFn = rockAimFn()
    end
    if CFG.hitCrit and Fn.readCritPos(rock) then
        enableCrit()
    else
        if not moveToRock() then
            critFn = nil
            return false
        end
        critFn = rockAimFn()
    end

    local t0 = os.clock()
    local skipFor = 30
    local bestHP, lastDrop = nil, os.clock()
    local hpNilCount = 0
    local finished = false
    local lastMobCheck = 0
    local lastToolCheck = 0

    while alive and CFG.mining and rock:IsDescendantOf(workspace) and not abortRock
        and ((useCrit and not arrived) or os.clock() - t0 < CFG.rockTimeout) do

        if Fn.addonBusy() then
            if useCrit then arrived = false end -- addon อาจพาตัวไปที่อื่น ต้องบินกลับจุดคริใหม่
            t0, lastDrop = os.clock(), os.clock()
            RunService.Heartbeat:Wait()
            continue
        end

        -- ตายแล้วเกิดใหม่: hoverCF ถูกเคลียร์ไว้ (CharacterAdded) ต้องเริ่มลอยใหม่
        -- ไม่งั้นตัวละครยืนรออยู่ที่จุดเกิดจนหมดเวลา (สาเหตุยืนนิ่งค้างที่น่าจะเจอบ่อยสุด)
        if not hoverCF then
            if not hrp() then
                RunService.Heartbeat:Wait() -- ตัวละครยังโหลดไม่เสร็จ
                continue
            end
            if CFG.hitCrit and Fn.readCritPos(rock) then
                enableCrit()
            else
                useCrit, critFn = false, nil
                if not moveToRock() then
                    t0, lastDrop = os.clock(), os.clock()
                    RunService.Heartbeat:Wait()
                    continue
                end
                critFn = rockAimFn()
            end
            t0, lastDrop = os.clock(), os.clock()
            RunService.Heartbeat:Wait()
            continue
        end

        -- ไม่ได้ถือพิกแอกซ์ (เช่นเพิ่งเกิดใหม่ หรือหลังสู้มอน) ให้หยิบใหม่ เช็คทุก 1 วิ
        if os.clock() - lastToolCheck >= 1 and os.clock() >= Addons.toolSwapUntil then
            lastToolCheck = os.clock()
            local hum = getHumanoid()
            if hum and hum.Health > 0 and not Fn.heldToolMatches(true) then Fn.equipPickaxeTool() end
        end

        if os.clock() - lastMobCheck >= 0.5 then
            lastMobCheck = os.clock()
            local mob = Fn.findNearbyMonster()
            if mob then
                if Fn.equipWeaponTool() then
                    critFn = nil
                    Fn.attackMonster(mob)
                    Fn.equipPickaxeTool()
                    if rock:IsDescendantOf(workspace) then
                        if useCrit then
                            enableCrit()
                        else
                            moveToRock()
                            critFn = rockAimFn()
                        end
                    end
                    t0, lastDrop = os.clock(), os.clock()
                else
                    skipped[mob] = os.clock() + 30
                end
            end
        end

        if CFG.hitCrit and not useCrit and Fn.readCritPos(rock) then enableCrit() end

        local ready = true
        if useCrit and not arrived then
            local goal = critFn and critFn()
            if goal and hoverCF and (hoverCF.Position - goal).Magnitude < 2 then
                arrived = true
                t0, lastDrop = os.clock(), os.clock()
            elseif not goal then
                -- หินหาย/เปลี่ยนสภาพ (หาจุดกึ่งกลางไม่ได้) เปลี่ยนไปบินหาตัวหินแทน ไม่ยืนรอ 30 วิ
                useCrit, critFn = false, nil
                moveToRock()
                critFn = rockAimFn()
                t0, lastDrop = os.clock(), os.clock()
            elseif os.clock() > arriveDeadline then
                arrived = true
                t0, lastDrop = os.clock(), os.clock()
            else
                ready = false
            end
        end

        if not ready then
            RunService.Heartbeat:Wait()
        else
            -- กันยิงตีลม: พักให้ addon หรือถูกมอนผลักแล้วตัวหลุดออกจากจุดตี -> บินเข้าใกล้ใหม่ก่อน
            if hoverCF then
                if useCrit then
                    local g = critFn and critFn()
                    if g and (hoverCF.Position - g).Magnitude > MINE_REACH then
                        arrived = false -- บินกลับจุดคริใหม่ในรอบถัดไป
                        RunService.Heartbeat:Wait()
                        continue
                    end
                else
                    local rp = Fn.rockPart(rock)
                    local g = rockGoal()
                    if rp and g and (hoverCF.Position - g).Magnitude > MINE_REACH then
                        if not moveToRock() then
                            critFn = nil
                            return false
                        end
                        critFn = rockAimFn()
                        t0, lastDrop = os.clock(), os.clock()
                        RunService.Heartbeat:Wait()
                        continue
                    end
                end
            end

            if decision == "unknown" then
                decision, oreText = Fn.oreDecision(rock)
                if (decision :: string) == "skip" then
                    skipForSeconds(CFG.oreSkipSeconds, "recheck", oreText)
                    skipFor = CFG.oreSkipSeconds
                    break
                end
            end

            local hp = readRockHP(rock)
            -- เคยอ่านเลือดได้แล้วป้ายเลือดหายไปหลายครั้งติดกัน = หินแตกแล้ว ไม่ต้องรอ model หาย
            -- (กันอ่านพลาดครั้งเดียวแล้วเข้าใจว่าหินแตก)
            if hp ~= nil then
                hpNilCount = 0
            elseif bestHP ~= nil then
                hpNilCount = hpNilCount + 1
            end
            local rockGone = not rock:IsDescendantOf(workspace) or Fn.rockPart(rock) == nil
            if (hp and hp <= 0) or (hp == nil and bestHP ~= nil and (rockGone or hpNilCount >= 5)) then
                finished = true
                break
            end
            local line = Fn.L("mining") .. rock.Name
            if oreText ~= "" then line = line .. " | " .. oreText end
            if useCrit then line = line .. " | crit" end
            if hp then
                line = line .. " | HP " .. tostring(hp)
                if bestHP == nil or hp < bestHP then
                    bestHP, lastDrop = hp, os.clock()
                    Fn.markProgress() -- เลือดหินลด = ตีโดน
                elseif os.clock() - lastDrop > CFG.stuckSeconds then
                    break
                end
            else
                Fn.markProgress() -- อ่านเลือดไม่ได้ ตัดสินไม่ได้ว่าติดไหม ให้ rockTimeout คุมเวลาแทน
            end
            setStatus(line)

            Fn.doHit()
            task.wait(CFG.hitDelay)
        end
    end
    critFn = nil
    -- ไว้หาว่าเสียเวลาตรงไหน: ออกจากหินหลังเลือดลดครั้งสุดท้ายกี่วิ
    print(("[ForgeMS][Timing] rock=%s wait=%.1fs hp=%s"):format(rock.Name, os.clock() - lastDrop, tostring(readRockHP(rock))))

    if finished then
        Fn.markSkip(rock, 30)
        return true
    end

    local gone = not rock:IsDescendantOf(workspace)
    if not gone then skipForSeconds(skipFor, "loop-end", oreText) end
    return gone
end

local selectedSellRarities = {}
for _, n in ipairs(CFG.sellRarities) do selectedSellRarities[n] = true end
local seenSellRarities = {}
local sellItemCache = {}
local lastSellOres = 0
local lastSellInfo = { state = "never", items = 0, reasonKey = nil, at = 0 }


function Fn.stashSellPick()
    local pg = lp:FindFirstChildOfClass("PlayerGui")
    local stash = pg and pg:FindFirstChild("Menu")
    stash = stash and stash:FindFirstChild("Frame")
    stash = stash and stash:FindFirstChild("Frame")
    stash = stash and stash:FindFirstChild("Menus")
    stash = stash and stash:FindFirstChild("Stash")
    stash = stash and stash:FindFirstChild("SellPick")
    return stash
end

------------------------------------------------------------
-- ขายผ่านหน้า UI ในเกม (Menu > Stash > SellPick > Title -> Sell.MiscSell)
------------------------------------------------------------
local sellUi = (function()
for _, r in ipairs(SELL_RARITIES) do seenSellRarities[r] = true end

function Fn.isRaritySelected(name)
    local low = tostring(name):lower()
    for k, v in pairs(selectedSellRarities) do
        if v and k:lower() == low then return true end
    end
    return false
end

function Fn.sellUiFrame()
    local pg = lp:FindFirstChildOfClass("PlayerGui")
    if not pg then return nil end
    local sellGui = pg:FindFirstChild("Sell")
    local misc = sellGui and sellGui:FindFirstChild("MiscSell")
    local f = misc and misc:FindFirstChild("Frame")
    if f then return f end
    for _, d in ipairs(pg:GetDescendants()) do
        if d.Name == "MiscSell" then
            return d:FindFirstChild("Frame") or d
        end
    end
    return nil
end

local guiShown = Addons.gameUi.guiShown

local findClickableButton = Addons.gameUi.findClickableButton

local guiSignalClick = Addons.gameUi.guiSignalClick

function Fn.findVisibleNamed(root, name, wantButton)
    if not root then return nil end
    for _, d in ipairs(root:GetDescendants()) do
        if d.Name == name and (not wantButton or d:IsA("GuiButton")) and guiShown(d) then
            return d
        end
    end
    return nil
end

local guiClick = Addons.gameUi.guiClick

function Fn.widgetSelectedState(w)
    if not w then return nil end
    -- วนดูครบก่อน: เจอ true ตัวไหนถือว่าเลือกอยู่ (ไม่ให้ Attribute false ตัวแรกบัง true)
    -- ไม่นับ Enabled เพราะแปลว่ากดได้ไหม ไม่ได้แปลว่าเลือกอยู่
    local firstBool = nil
    for _, k in ipairs({ "Selected", "IsSelected", "Active", "IsActive", "Toggled", "On", "Chosen" }) do
        local v = w:GetAttribute(k)
        if type(v) == "boolean" then
            if v == true then return true end
            if firstBool == nil then firstBool = v end
        end
    end
    if firstBool ~= nil then return firstBool end
    for _, name in ipairs({ "Selected", "IsSelected", "Active", "Toggled" }) do
        local vc = w:FindFirstChild(name)
        if vc and vc:IsA("ValueBase") and type(vc.Value) == "boolean" then return vc.Value end
    end
    for _, d in ipairs(w:GetDescendants()) do
        local n = d.Name:lower()
        if n == "selected" or n == "check" or n == "checkmark" or n == "tick" or n == "indicator" or n == "on" then
            if d:IsA("ValueBase") and d.Value == true then return true end
            if d:IsA("GuiObject") and d.Visible and d.AbsoluteSize.X > 0 and d.AbsoluteSize.Y > 0 then return true end
        end
    end
    return nil
end

function Fn.chipRarity(chip)
    local texts = {}
    if chip:IsA("TextLabel") or chip:IsA("TextButton") then table.insert(texts, chip.Text) end
    for _, d in ipairs(chip:GetDescendants()) do
        if d:IsA("TextLabel") or d:IsA("TextButton") then table.insert(texts, d.Text) end
    end
    for _, tx in ipairs(texts) do
        local low = (tostring(tx):match("^%s*(.-)%s*$") or ""):lower()
        for _, r in ipairs(SELL_RARITIES) do
            if low == r:lower() then return r end
        end
    end
    local nl = chip.Name:lower()
    for _, r in ipairs(SELL_RARITIES) do
        if nl == r:lower() then return r end
    end
    return nil
end

function Fn.sellButtonText(d)
    local hay = string.lower(d.Name)
    if d:IsA("TextButton") then hay = hay .. " " .. string.lower(tostring(d.Text)) end
    for _, c in ipairs(d:GetDescendants()) do
        if c:IsA("TextLabel") or c:IsA("TextButton") then
            hay = hay .. " " .. string.lower(tostring(c.Text))
        end
    end
    return hay
end

-- เปิดเมนูเกม/แท็บ Stash ก่อนคลิก SellPick (ไม่บังคับเปิด ScreenGui เอง)
function Fn.tryOpenStash(pg, keywords)
    local d0 = Fn.stashSellPick()
    if d0 and guiShown(d0) then return true end
    local ownGui = pg:FindFirstChild("ForgeMineSellUI")
    local tried = 0
    for _, d in ipairs(pg:GetDescendants()) do
        if d:IsA("GuiButton") and guiShown(d) and not (ownGui and d:IsDescendantOf(ownGui)) then
            local hay = Fn.sellButtonText(d)
            local match = false
            for _, kw in ipairs(keywords) do
                if hay:find(kw, 1, true) then match = true; break end
            end
            if match then
                tried = tried + 1
                guiSignalClick(d)
                for _ = 1, 6 do
                    task.wait(0.1)
                    local p = Fn.stashSellPick()
                    if p and guiShown(p) then return true end
                end
                if d.Parent and guiShown(d) then guiClick(d) end
                for _ = 1, 6 do
                    task.wait(0.1)
                    local p = Fn.stashSellPick()
                    if p and guiShown(p) then return true end
                end
            end
        end
    end
    local p = Fn.stashSellPick()
    print(("[ForgeMS][SellUI] stash open [%s]: tried=%d pick=%s shown=%s"):format(
        table.concat(keywords, ","), tried, p and p:GetFullName() or "nil", tostring(p and guiShown(p))))
    return false
end

function Fn.openSellUi()
    local frame = Fn.sellUiFrame()
    if guiShown(frame) then return frame end
    local pg = lp:FindFirstChildOfClass("PlayerGui")
    if not pg then return nil end

    local function tryClickSellPick()
        local pick = Fn.stashSellPick()
        if not pick then
            for _, d in ipairs(pg:GetDescendants()) do
                if d.Name == "SellPick" then pick = d; break end
            end
        end
        if not pick then return false, "SellPick not found" end
        local cands, seen = {}, {}
        local function add(o)
            if o and o.Parent and #cands < 4 and not seen[o] then
                seen[o] = true
                cands[#cands + 1] = o
            end
        end
        local title = pick:FindFirstChild("Frame") and pick.Frame:FindFirstChild("Title")
        add(title)
        add(title and title.Parent)
        add(pick)
        for _, d in ipairs(pick:GetDescendants()) do
            if d:IsA("GuiButton") then
                local txt = (d:IsA("TextButton") and tostring(d.Text) or ""):lower()
                if d.Name:lower():find("sell") or txt:find("sell") or txt:find("ขาย") then add(d) end
            end
        end
        print(("[ForgeMS][SellUI] tryClickSellPick pick=%s cands=%d"):format(
            pick and pick:GetFullName() or "nil", #cands))
        for i, cand in ipairs(cands) do
            print(("[ForgeMS][SellUI] cand#%d name=%s class=%s shown=%s pos=%s"):format(
                i, tostring(cand.Name), cand.ClassName,
                tostring(cand:IsA("GuiObject") and guiShown(cand)),
                (cand:IsA("GuiObject") and cand.AbsolutePosition.X .. "," .. cand.AbsolutePosition.Y) or "n/a"))
            for _, signalOnly in ipairs({ true, false }) do
                print(("[ForgeMS][SellUI] click cand#%d signalOnly=%s"):format(i, tostring(signalOnly)))
                if signalOnly then
                    guiSignalClick(cand)
                else
                    guiClick(cand)
                end
                for _ = 1, 6 do
                    task.wait(0.1)
                    frame = Fn.sellUiFrame()
                    if guiShown(frame) then
                        print(("[ForgeMS][SellUI] opened after cand#%d signalOnly=%s"):format(i, tostring(signalOnly)))
                        return true, pick
                    end
                end
            end
        end
        print("[ForgeMS][SellUI] tryClickSellPick failed: no sell UI after all candidates")
        return false, pick
    end

    local pick = Fn.stashSellPick()
    print(("[ForgeMS][SellUI] open try: pick=%s shown=%s"):format(
        pick and pick:GetFullName() or "nil", tostring(pick and guiShown(pick))))
    -- ถ้าเมนูเกม/Stash ถูกซ่อนอยู่ ให้เปิดเมนูแล้วคลิกแท็บ Stash ก่อน
    if not pick or not guiShown(pick) then
        if Fn.tryOpenStash(pg, { "menu", "เมนู" }) then
            print("[ForgeMS][SellUI] game menu opened")
        end
        if Fn.tryOpenStash(pg, { "stash", "กระเป๋า", "inventory" }) then
            print("[ForgeMS][SellUI] stash tab opened")
        end
    end
    local ok, info = tryClickSellPick()
    if ok then return frame end
    -- รอบ 2: ถ้ายังไม่เปิด ให้เปิดเมนู/Stash อีกครั้งแล้วคลิก SellPick ซ้ำ
    Fn.tryOpenStash(pg, { "menu", "เมนู" })
    Fn.tryOpenStash(pg, { "stash", "กระเป๋า", "inventory" })
    local ok2 = tryClickSellPick()
    if ok2 then return frame end
    print("[ForgeMS][SellUI] sell UI did not open | info=" .. tostring(info))
    return nil
end

function Fn.selectSellRarityChips(frame)
    local row = Fn.findVisibleNamed(frame, "ChipRow", false) or frame:FindFirstChild("ChipRow", true)
    if not row then
        print("[ForgeMS][SellUI] ChipRow not found")
        return false
    end
    local found = 0
    print("[ForgeMS][SellUI] ChipRow children=" .. tostring(#row:GetChildren()))
    for _, chip in ipairs(row:GetChildren()) do
        if chip:IsA("GuiObject") then
            local rarity = Fn.chipRarity(chip)
            -- รวมข้อความใน chip ไว้ลง log วินิจฉัย
            local labelParts = {}
            if chip:IsA("TextLabel") or chip:IsA("TextButton") then
                labelParts[#labelParts + 1] = tostring(chip.Text or "")
            end
            for _, d in ipairs(chip:GetDescendants()) do
                if d:IsA("TextLabel") or d:IsA("TextButton") then
                    local tx = tostring(d.Text or "")
                    if tx ~= "" then labelParts[#labelParts + 1] = tx end
                end
            end
            local labelText = table.concat(labelParts, "/")
            if rarity then
                found = found + 1
                local want = Fn.isRaritySelected(rarity)
                local state = Fn.widgetSelectedState(chip)
                local btn = findClickableButton(chip)
                if state == nil and btn and btn ~= chip then state = Fn.widgetSelectedState(btn) end
                print(("[ForgeMS][SellUI] chip name=%s label=%s rarity=%s state=%s want=%s"):format(
                    tostring(chip.Name), labelText, tostring(rarity), tostring(state), tostring(want)))
                if want and state ~= true then
                    guiClick(chip, false)
                    task.wait(0.15)
                    print(("[ForgeMS][SellUI] chip clicked name=%s -> stateNow=%s"):format(
                        tostring(chip.Name), tostring(Fn.widgetSelectedState(chip))))
                elseif not want and state == true then
                    guiClick(chip, false)
                    task.wait(0.15)
                    print(("[ForgeMS][SellUI] chip clicked name=%s -> stateNow=%s"):format(
                        tostring(chip.Name), tostring(Fn.widgetSelectedState(chip))))
                end
            else
                print(("[ForgeMS][SellUI] chip skip name=%s label=%s (no rarity match)"):format(
                    tostring(chip.Name), labelText))
            end
        end
    end
    if found == 0 then
        -- ไม่เจอปุ่ม rarity ใน ChipRow: ถ้ามี rarity ที่ตั้งเก็บไว้ ข้ามการขายกันขายผิด
        for _, r in ipairs(SELL_RARITIES) do
            if not Fn.isRaritySelected(r) then
                print("[ForgeMS][SellUI] rarity chips not found in ChipRow; keep-rarity set, skip sell")
                return false
            end
        end
    end
    task.wait(0.2)
    return true
end

function Fn.clickSellTab(frame, tabName)
    local tabBar = frame and frame:FindFirstChild("TabBar", true)
    local tabs = tabBar and tabBar:FindFirstChild("Tabs", true)
    if not tabs then return false end
    local target = nil
    for _, c in ipairs(tabs:GetChildren()) do
        if c:IsA("GuiButton") and c.Name:lower() == tostring(tabName):lower() then
            target = c
            break
        end
    end
    if not target then return false end
    guiClick(target)
    task.wait(0.25)
    return true
end

function Fn.closeSellUi(frame)
    local cur = Fn.sellUiFrame() or frame
    if not (cur and guiShown(cur)) then return end
    for _, name in ipairs({ "Close", "CloseButton", "Exit", "X" }) do
        local c = Fn.findVisibleNamed(cur, name, true) or cur:FindFirstChild(name, true)
        if c and c:IsA("GuiButton") and guiShown(c) then
            guiClick(c)
            task.wait(0.15)
            if not guiShown(cur) then return end
        end
    end
end

function Fn.sellOneCategory(tabName)
    local frame = Fn.openSellUi()
    if not frame then return false end
    if tabName then
        local okTab = Fn.clickSellTab(frame, tabName)
        if not okTab and tabName ~= "Ore" then
            print("[ForgeMS][SellUI] tab not found: " .. tostring(tabName))
            Fn.closeSellUi(frame)
            return false
        end
        frame = Fn.sellUiFrame() or frame
    end
    if not Fn.selectSellRarityChips(frame) then
        Fn.closeSellUi(frame)
        return false
    end
    local accept = Fn.findVisibleNamed(frame, "Accept", true) or frame:FindFirstChild("Accept", true)
    if not (accept and accept:IsA("GuiButton")) then
        print("[ForgeMS][SellUI] Accept button not found")
        Fn.closeSellUi(frame)
        return false
    end
    guiClick(accept)
    local yes
    for _ = 1, 12 do
        task.wait(0.15)
        -- เกมอาจสร้าง frame ใหม่หลังกด Accept: อ่าน frame ล่าสุดแทนตัวเก่า
        local cur = Fn.sellUiFrame() or frame
        local yesNo = Fn.findVisibleNamed(cur, "YesNo", false) or cur:FindFirstChild("YesNo", true)
        yes = Fn.findVisibleNamed(yesNo, "Yes", true)
        if not yes then
            local buttons = yesNo and yesNo:FindFirstChild("Buttons", true)
            yes = buttons and buttons:FindFirstChild("Yes", true) or (yesNo and yesNo:FindFirstChild("Yes", true))
        end
        if yes and yes:IsA("GuiButton") and guiShown(yes) then break end
        yes = nil
    end
    if not yes then
        print("[ForgeMS][SellUI] Yes button not found for " .. tostring(tabName or "Ore"))
        Fn.closeSellUi(frame)
        return false
    end
    guiClick(yes)
    -- รอหน้าขายปิดเอง ถ้ายังค้างให้กดปุ่มปิด
    local closed = false
    for _ = 1, 12 do
        task.wait(0.15)
        if not guiShown(frame) then closed = true; break end
    end
    if not closed and guiShown(frame) then Fn.closeSellUi(frame) end
    return true
end

function Fn.uiSellOres(categories)
    local results = {}
    if type(categories) ~= "table" then categories = { "Ore" } end
    for _, cat in ipairs(categories) do
        local ok = Fn.sellOneCategory(cat)
        results[cat] = ok
        task.wait(0.15)
    end
    return results
end
return { sell = Fn.uiSellOres }
end)()

------------------------------------------------------------
-- Loadout: สลับ Loadout ในเกม (Menu > Tools > Avatar > Main > Loadouts > Chips)
------------------------------------------------------------
local loadout = (function()
    local okV, VIM = pcall(function()
        return game:GetService("VirtualInputManager")
    end)
    if not okV then VIM = nil end
    local lastKey, lastTryAt = nil, 0
    local scanCache, scanAt = nil, 0

    local function frame()
        local pg = lp:FindFirstChildOfClass("PlayerGui")
        local menu = pg and pg:FindFirstChild("Menu")
        local node = menu
        for _, name in ipairs({ "Frame", "Frame", "Menus", "Tools", "Avatar", "Main" }) do
            node = node and node:FindFirstChild(name)
        end
        local lo = node and node:FindFirstChild("Loadouts")
        if not (lo and lo:FindFirstChild("Chips")) and pg then
            -- ทางตรงไม่เจอ: ไล่ทั้ง PlayerGui แต่จำผลไว้ 5 วิ (เดิมไล่ทุกเฟรมตอนเมนูยังไม่โหลด)
            if scanCache and scanCache.Parent and os.clock() - scanAt < 5 then
                lo = scanCache
            elseif os.clock() - scanAt >= 5 then
                scanAt = os.clock()
                scanCache = nil
                for _, d in ipairs(pg:GetDescendants()) do
                    if d.Name == "Loadouts" and d:FindFirstChild("Chips") and d:FindFirstChild("Equip") then
                        scanCache = d; break
                    end
                end
                if scanCache then lo = scanCache end
            end
        end
        return lo
    end

    local function chipFor(lo, n)
        local chips = lo and lo:FindFirstChild("Chips")
        return chips and chips:FindFirstChild(tostring(n))
    end

    local function chipVisible(lo, n, childName)
        local chip = chipFor(lo, n)
        local main = chip and chip:FindFirstChild("Main")
        local c = main and main:FindFirstChild(childName)
        if not c then c = chip and chip:FindFirstChild(childName) end
        return c ~= nil and c.Visible == true
    end

    local function onScreen(obj)
        if not obj or not obj.Parent then return false end
        local cur = obj
        while cur do
            if cur:IsA("LayerCollector") then
                if cur.Enabled == false then return false end
                break
            end
            if cur:IsA("GuiObject") then
                if cur.Visible == false then return false end
                if cur.AbsoluteSize.X <= 0 or cur.AbsoluteSize.Y <= 0 then return false end
            end
            cur = cur.Parent
        end
        return true
    end

    local function vimClick(obj)
        if not VIM or not onScreen(obj) then return false end
        local p, s = obj.AbsolutePosition, obj.AbsoluteSize
        if s.X <= 0 or s.Y <= 0 then return false end
        local x, y = math.floor(p.X + s.X / 2), math.floor(p.Y + s.Y / 2)
        local ok = pcall(function()
            VIM:SendMouseButtonEvent(x, y, 0, true, game, 0)
        end)
        if not ok then return false end
        task.wait(0.05)
        pcall(function()
            VIM:SendMouseButtonEvent(x, y, 0, false, game, 0)
        end)
        return true
    end

    local function signalClick(btn)
        if not btn or not btn.Parent or not firesignal then return false end
        local fired = false
        if getconnections then
            local ok, conns = pcall(getconnections, btn.MouseButton1Click)
            if ok and conns and #conns > 0 then
                fired = pcall(firesignal, btn.MouseButton1Click)
            end
            if not fired then
                ok, conns = pcall(getconnections, btn.Activated)
                if ok and conns and #conns > 0 then
                    fired = pcall(firesignal, btn.Activated)
                end
            end
        end
        if not fired then
            fired = pcall(firesignal, btn.MouseButton1Click)
        end
        return fired
    end

    local function waitWorn(lo, n)
        for _ = 1, 15 do
            task.wait(0.1)
            if chipVisible(lo, n, "Worn") then return true end
        end
        return false
    end

    local function tryEquip(lo, n, useVim)
        local chip = chipFor(lo, n)
        local equip = lo:FindFirstChild("Equip")
        if not (chip and equip) then return false end
        if useVim then vimClick(chip) else signalClick(chip) end
        task.wait(0.2)
        if useVim then vimClick(equip) else signalClick(equip) end
        return waitWorn(lo, n)
    end

    local function apply(n)
        n = tonumber(n) or 0
        if n <= 0 then return true end
        local lo = frame()
        if not lo then
            print("[ForgeMS][Loadout] Loadouts UI not found")
            return false
        end
        if chipVisible(lo, n, "Worn") then return true end
        if chipVisible(lo, n, "Locked") then
            print(("[ForgeMS][Loadout] loadout %d is locked"):format(n))
            return false
        end
        if not chipFor(lo, n) then
            print(("[ForgeMS][Loadout] loadout %d not found"):format(n))
            return false
        end
        -- ลองยิง signal ก่อน (ใช้ได้แม้เมนูเกมปิด) ถ้าไม่ติดค่อยคลิกเมาส์จริง
        if tryEquip(lo, n, false) then return true end
        if tryEquip(lo, n, true) then return true end
        return false
    end

    local function applyForMode(mode)
        local n = (mode == "mob") and (tonumber(CFG.mobLoadout) or 0) or (tonumber(CFG.mineLoadout) or 0)
        if n <= 0 then return true end
        local lo = frame()
        if lo and chipVisible(lo, n, "Worn") then return true end
        local key = mode .. ":" .. tostring(n)
        if key == lastKey and os.clock() - lastTryAt < 5 then return false end
        lastKey, lastTryAt = key, os.clock()
        local ok = apply(n)
        if ok then
            print(("[ForgeMS][Loadout] %s -> loadout %d"):format(mode, n))
            task.wait(0.35)
        end
        return ok
    end

    return { applyForMode = applyForMode, apply = apply }
end)()

------------------------------------------------------------
-- Stash (กระเป๋าในเกม): อ่านจำนวน item/แร่แต่ละหมวดจาก UI Stash
-- โครงสร้าง: Menu.Frame.Frame.Menus.Stash
--   Background (ScrollingFrame) -> การ์ด item: Main.ItemName, Quantity ("xN"), Favorite
--   TabBar.Tabs -> All / Ore / Essence / Quest / Rune / Consumables (แต่ละแท็บมี Count)
------------------------------------------------------------
local stash = (function()
    local function frame()
        local pick = Fn.stashSellPick()
        local node = pick and pick.Parent
        if node and node.Name == "Stash" and node:FindFirstChild("Background") then return node end
        local pg = lp:FindFirstChildOfClass("PlayerGui")
        local m = pg and pg:FindFirstChild("Menu")
        node = m
        for _, n in ipairs({ "Frame", "Frame", "Menus", "Stash" }) do node = node and node:FindFirstChild(n) end
        if node and node:FindFirstChild("Background") then return node end
        if pg then
            for _, d in ipairs(pg:GetDescendants()) do
                if d.Name == "Stash" and d:FindFirstChild("Background") and d:FindFirstChild("TabBar") then
                    return d
                end
            end
        end
        return nil
    end

    local function tabButton(st, tabName)
        local bar = st and st:FindFirstChild("TabBar", true)
        local tabs = bar and bar:FindFirstChild("Tabs", true)
        if not tabs then return nil end
        for _, c in ipairs(tabs:GetChildren()) do
            if c:IsA("GuiButton") and c.Name:lower() == tostring(tabName):lower() then return c end
        end
        return nil
    end

    -- แปลงข้อความจำนวน "1.5k" / "2m" / "1,234" / "12" เป็นตัวเลข; คืน nil ถ้าอ่านไม่ได้ (ไม่เดา)
    local function parseCountText(text)
        if type(text) ~= "string" then return nil end
        local s = text:lower():gsub(",", ""):gsub("%s+", "")
        if s == "" then return nil end
        local plain = tonumber(s)
        if plain then return plain end
        local numPart, suffix = s:match("^(%d+%.?%d*)([kmb])$")
        if numPart then
            local mult = (suffix == "k") and 1000 or (suffix == "m") and 1000000 or 1000000000
            return tonumber(numPart) * mult
        end
        local d = s:match("(%d+%.?%d*)")
        return d and tonumber(d) or nil
    end

    local function counts(st)
        st = st or frame()
        if not st then return nil end
        local out = {}
        for _, name in ipairs({ "All", "Ore", "Essence", "Quest", "Rune", "Consumables" }) do
            local btn = tabButton(st, name)
            local cnt = btn and btn:FindFirstChild("Count", true)
            if cnt and cnt:IsA("TextLabel") then
                out[name] = parseCountText(cnt.Text)
            end
        end
        return out
    end

    local lastDebug = "none"

    local function rarityFromCard(card, name)
        local r = oreRarity[name]
        if r then return r end
        for _, root in ipairs({ card, card.Parent }) do
            if root then
                for k, v in pairs(root:GetAttributes()) do
                    if type(k) == "string" and k:lower() == "rarity" and type(v) == "string" then
                        for _, rn in ipairs(SELL_RARITIES) do
                            if rn:lower() == v:lower() then return rn end
                        end
                    end
                end
            end
        end
        for _, d in ipairs(card:GetDescendants()) do
            for k, v in pairs(d:GetAttributes()) do
                if type(k) == "string" and k:lower() == "rarity" and type(v) == "string" then
                    for _, rn in ipairs(SELL_RARITIES) do
                        if rn:lower() == v:lower() then return rn end
                    end
                end
            end
            if (d.Name == "Rarity" or d.Name == "RarityValue") and d:IsA("ValueBase") and type(d.Value) == "string" then
                for _, rn in ipairs(SELL_RARITIES) do
                    if rn:lower() == d.Value:lower() then return rn end
                end
            end
            if d:IsA("TextLabel") or d:IsA("TextButton") then
                local t = (tostring(d.Text):match("^%s*(.-)%s*$") or ""):lower()
                for _, rn in ipairs(SELL_RARITIES) do
                    if t == rn:lower() then return rn end
                end
            end
        end
        return nil
    end

    local function read(st)
        st = st or frame()
        if not st then return {} end
        local items = {}
        local seenHolders = {}
        local nodes, holdersSeen = 0, 0
        local function isFavNode(o)
            if not o or not o:IsA("GuiObject") then return false end
            if o.Visible ~= true then return false end
            if o:IsA("ImageLabel") and o.ImageTransparency >= 0.99 then return false end
            return true
        end
        local function favDebug(o)
            if not o or not o:IsA("GuiObject") then return "none" end
            return "vis=" .. tostring(o.Visible)
                .. ",tr=" .. tostring(o:IsA("ImageLabel") and o.ImageTransparency or "n/a")
                .. ",size=" .. tostring(o.AbsoluteSize.X) .. "x" .. tostring(o.AbsoluteSize.Y)
        end
        local function favFromHolder(h)
            if not h then return false end
            for _, root in ipairs({ h, h.Parent }) do
                if root then
                    for k, v in pairs(root:GetAttributes()) do
                        local lk = tostring(k):lower()
                        if lk:find("fav") and v == true then return true end
                    end
                end
            end
            for _, d in ipairs(h:GetDescendants()) do
                if d.Name:lower():find("fav") and d:IsA("GuiObject") and d.Visible == true then
                    if d:IsA("ImageLabel") or d:IsA("ImageButton") then
                        if (d.ImageTransparency or 0) < 0.99 then return true end
                    else
                        return true
                    end
                end
            end
            for _, name in ipairs({ "Fav", "Favorite", "Favourited", "Favorited", "IsFavorite", "IsFav" }) do
                local c = h:FindFirstChild(name, true)
                if c and c:IsA("ValueBase") and c.Value == true then return true end
            end
            return false
        end
        local function guidFromHolder(h)
            if not h then return nil end
            for _, root in ipairs({ h, h.Parent }) do
                if root then
                    for k, v in pairs(root:GetAttributes()) do
                        local lk = tostring(k):lower()
                        if (lk == "guid" or lk == "id" or lk == "itemid" or lk == "itemguid" or lk:find("guid"))
                            and type(v) == "string" and v ~= "" then
                            return v
                        end
                    end
                end
            end
            for _, d in ipairs(h:GetDescendants()) do
                if d:IsA("ValueBase") then
                    local lk = d.Name:lower()
                    if lk:find("guid") or lk == "id" or lk == "itemid" then
                        if type(d.Value) == "string" and d.Value ~= "" then return d.Value end
                    end
                end
            end
            return nil
        end
        -- สแกน ItemName ทุกตัวใน Stash (ไม่ผูกกับชื่อ container) ใช้ parent เป็น "holder" ของการ์ด
        for _, d in ipairs(st:GetDescendants()) do
            if d.Name == "ItemName" and (d:IsA("TextLabel") or d:IsA("TextButton")) then
                local name = Fn.cleanOreName(d.Text)
                if name ~= "" then
                    nodes = nodes + 1
                    local holder = d.Parent
                    if holder and not seenHolders[holder] then
                        seenHolders[holder] = true
                        holdersSeen = holdersSeen + 1
                        local qObj = holder:FindFirstChild("Quantity", true) or holder.Parent and holder.Parent:FindFirstChild("Quantity", true)
                        local qty = qObj and tonumber((tostring(qObj.Text):match("(%d+)") or "")) or nil
                        if not qty or qty < 1 then qty = 1 end
                        local favObj = holder:FindFirstChild("Favorite", true) or (holder.Parent and holder.Parent:FindFirstChild("Favorite", true))
                        local fav = favFromHolder(holder)
                        if favObj and isFavNode(favObj) then fav = true end
                        local rar = rarityFromCard(holder, name)
                        local guid = guidFromHolder(holder)
                        table.insert(items, { name = name, count = qty, fav = fav, rarity = rar, favDbg = favDebug(favObj), guid = guid })
                    end
                end
            end
        end
        lastDebug = ("nodes=%d holders=%d items=%d"):format(nodes, holdersSeen, #items)
        return items
    end

    local function summary(st)
        local c = counts(st)
        if not c then return "stash UI not found" end
        local parts = {}
        for _, name in ipairs({ "All", "Ore", "Essence", "Quest", "Rune", "Consumables" }) do
            if c[name] ~= nil then parts[#parts + 1] = name .. "=" .. tostring(c[name]) end
        end
        return table.concat(parts, " ")
    end

    return { frame = frame, counts = counts, read = read, summary = summary, debug = function() return lastDebug end }
end)()

function Fn.collectSellItems()
    sellItemCache = {}
    Fn.learnOreRarities()
    for _, r in pairs(oreRarity) do seenSellRarities[r] = true end
    -- 1) อ่านจากกระเป๋า Stash ก่อน (การ์ด ItemName/Quantity/Favorite ใช้ได้แม้เมนูเกมปิด)
    for _, it in ipairs(stash.read()) do
        local rarity = it.rarity
        if rarity then
            seenSellRarities[rarity] = true
            table.insert(sellItemCache, { name = it.name, rarity = rarity, fav = it.fav, count = math.max(1, it.count), counted = true, guid = it.guid })
        end
    end
    local pick = Fn.stashSellPick()
    if not pick or #sellItemCache > 0 then return sellItemCache end
    local function isFav(o)
        local cur = o
        while cur and cur ~= pick do
            for k, v in pairs(cur:GetAttributes()) do
                local lk = k:lower()
                if lk:find("fav") and v ~= false and v ~= nil and v ~= "" then return true end
            end
            for _, name in ipairs({ "Fav", "Favorite", "Favourited", "Favorited" }) do
                local c = cur:FindFirstChild(name)
                if c and c:IsA("ValueBase") and c.Value == true then return true end
            end
            if cur:IsA("GuiButton") then
                for _, d in ipairs(cur:GetDescendants()) do
                    if d.Name:lower():find("fav") then return true end
                end
            end
            cur = cur.Parent
        end
        return false
    end
    -- คืนค่า (จำนวน, อ่านได้จริงไหม) ถ้าอ่านไม่ได้คืน (1, false) ระบบ keep จะไม่ขายตัวนั้นเพื่อกันขายเกิน
    local function countOf(o)
        for _, k in ipairs({ "Amount", "Count", "Quantity", "Qty", "Stack", "Num" }) do
            local v = tonumber(o:GetAttribute(k))
            if v and v >= 1 then return math.floor(v), true end
        end
        for _, c in ipairs(o:GetChildren()) do
            if c:IsA("ValueBase") then local v = tonumber(c.Value); if v and v >= 1 then return math.floor(v), true end end
        end
        -- สำรอง: ป้ายข้อความบนปุ่มที่เขียนแบบ x12 หรือ 12x เท่านั้น (ไม่เอาเลขลอยๆ กันอ่านผิดเป็นราคา)
        for _, d in ipairs(o:GetDescendants()) do
            if d:IsA("TextLabel") then
                local v = tonumber(d.Text:match("^%s*[xX]%s*(%d+)%s*$") or d.Text:match("^%s*(%d+)%s*[xX]%s*$"))
                if v and v >= 1 then return math.floor(v), true end
            end
        end
        return 1, false
    end
    local function scan(o, depth)
        if depth > 8 then return end
        if o:IsA("GuiButton") then
            local attrs = o:GetAttributes()
            local oreName = attrs.Name or attrs.OreName or attrs.Ore or o.Name
            local name = oreName and Fn.cleanOreName(oreName)
            if name and name ~= "" and oreRarity[name] then
                local rarity = oreRarity[name]
                seenSellRarities[rarity] = true
                local cnt, counted = countOf(o)
                table.insert(sellItemCache, {
                    name = name, rarity = rarity, fav = isFav(o), count = cnt, counted = counted,
                })
                return
            end
        end
        for _, c in ipairs(o:GetChildren()) do scan(c, depth + 1) end
    end
    scan(pick, 0)
    return sellItemCache
end

function Fn.raritySummary()
    local n, only = 0, nil
    for k in pairs(selectedSellRarities) do n = n + 1; only = k end
    if n == 0 then return Fn.L("rarityNone") end
    if n == 1 then return only end
    return n .. " " .. Fn.L("kinds")
end

local LOG_FILE = "ForgeMineSell_log.txt"
-- เขียนเหตุการณ์ (ขาย/forge ฯลฯ) ลงไฟล์เพิ่มจาก print เพื่อตรวจสอบภายหลัง
function Fn.logToFile(msg)
    if not (writefile or appendfile) then return end
    pcall(function()
        local line = tostring(os.date and os.date("%Y-%m-%d %H:%M:%S") or os.clock()) .. " " .. tostring(msg) .. "\n"
        if appendfile then
            appendfile(LOG_FILE, line)
        else
            local prev = ""
            if isfile and readfile and isfile(LOG_FILE) then prev = readfile(LOG_FILE) or "" end
            -- จำกัดขนาดไฟล์ไม่ให้ใหญ่เกิน ~200KB
            if #prev > 200000 then prev = prev:sub(-100000) end
            writefile(LOG_FILE, prev .. line)
        end
    end)
end

function Fn.trySellOres(force)
    if sellRunning or sellBusy then
        if force then print("[ForgeMS][SellManual] sell already running") end
        return
    end
    if not force and not CFG.autoSell then return end
    if not force and not CFG.mining then return end
    if next(selectedSellRarities) == nil then
        if force then
            print("[ForgeMS][SellManual] no rarities selected in 'Rarities to sell'")
            setStatus(Fn.L("rarityNone"))
        end
        return
    end
    if not force and (Fn.wallNow() - lastSellOres < CFG.sellInterval) then return end
    -- ห้ามขายซ้อนกับ AutoComet / AutoBoss / AutoPotion (รวมถึงตัว sell เอง)
    if Fn.addonBusy() then
        if force then print("[ForgeMS][SellManual] addon busy, try again later") end
        return
    end
    sellBusy = true
    lastSellOres = Fn.wallNow()
    lastSellInfo.state = "selling"
    lastSellInfo.at = lastSellOres
    Fn.logToFile("Sell: start (force=" .. tostring(force) .. ")")
    local okRun, errRun = pcall(function()
    local items = Fn.collectSellItems()
    if force then
        local selList = {}
        for k in pairs(selectedSellRarities) do selList[#selList + 1] = tostring(k) end
        table.sort(selList)
        local known = 0
        for _ in pairs(oreRarity) do known = known + 1 end
        print(("[ForgeMS][SellDiag] rarities=%s oreRarity=%d items=%d keep=%s stashDbg=%s"):format(table.concat(selList, ","), known, #items, tostring(CFG.keepOre), tostring(stash.debug())))
    end
    local sellMap, total = {}, 0
    local detail = {}
    local guidList, guidSeen = {}, {}
    local keep = math.max(0, math.floor(tonumber(CFG.keepOre) or 0))
    local sellEssence = CFG.sellEssence and true or false
    local sellRune = CFG.sellRune and true or false
    local sellQuest = CFG.sellQuest and true or false
    local sellConsumables = CFG.sellConsumables and true or false
    -- 0) เช็คกระเป๋า Stash ก่อนว่ามี item ประเภทไหนอยู่จริง
    local stashCounts = stash.counts()
    if stashCounts then print("[ForgeMS][Stash] " .. stash.summary()) end
    local stashOreCount = stashCounts and stashCounts.Ore or nil
    local stashEssenceCount = stashCounts and stashCounts.Essence or nil
    local stashRuneCount = stashCounts and stashCounts.Rune or nil
    local stashQuestCount = stashCounts and stashCounts.Quest or nil
    local stashConsumablesCount = stashCounts and stashCounts.Consumables or nil
    local wantEssence = sellEssence and stashEssenceCount ~= nil and stashEssenceCount > 0
    local wantRune = sellRune and stashRuneCount ~= nil and stashRuneCount > 0
    local wantQuest = sellQuest and stashQuestCount ~= nil and stashQuestCount > 0
    local wantConsumables = sellConsumables and stashConsumablesCount ~= nil and stashConsumablesCount > 0
    -- แร่ที่ Auto forge เลือกไว้ (เฉพาะตอน forge เปิดอยู่) ห้ามขาย ไม่งั้น forge ไม่มีแร่ใช้
    -- (ถ้า forge ไม่ได้เลือกแร่เลย = ใช้ทุกแร่ ไม่มีอะไรให้กัน)
    local forgeKeep, hasForgeKeep = {}, false
    local af = Addons.forge
    if af and af.getEnabled and af.getSelectedOres then
        local okE, forgeOn = pcall(af.getEnabled)
        local okS, sel = pcall(af.getSelectedOres)
        if okE and forgeOn and okS and type(sel) == "table" then
            for _, n in ipairs(sel) do
                forgeKeep[Fn.oreNameKey(Fn.cleanOreName(n))] = true
                hasForgeKeep = true
            end
        end
    end
    local canUiOre = (keep == 0) and (not hasForgeKeep) and stashOreCount ~= nil and stashOreCount > 0
    -- 1) รวมจำนวนต่อชนิดแร่ (เฉพาะ rarity ที่เลือก และไม่ติด Fav; ตัวที่ติด Fav ไม่นับเข้ากับ keep)
    local perOre, order = {}, {}
    for _, it in ipairs(items) do
        if it.rarity and selectedSellRarities[it.rarity] and not it.fav
            and not forgeKeep[Fn.oreNameKey(Fn.cleanOreName(it.name))] then
            if it.guid and not guidSeen[it.guid] then guidSeen[it.guid] = true; table.insert(guidList, it.guid) end
            local e = perOre[it.name]
            if not e then
                e = { name = it.name, rarity = it.rarity, count = 0, counted = true }
                perOre[it.name] = e
                table.insert(order, e)
            end
            e.count = e.count + math.max(1, math.floor(tonumber(it.count) or 1))
            if not it.counted then e.counted = false end
        end
    end
    -- 2) ขายเฉพาะส่วนที่เกิน keep (keep = 0 ขายหมดเหมือนเดิม)
    for _, e in ipairs(order) do
        local n = e.count
        if keep > 0 then
            if e.counted then
                n = e.count - keep
            else
                n = 0 -- อ่านจำนวนจริงไม่ได้ ไม่กล้าขาย เดี๋ยวขายเกินที่ตั้งเก็บไว้
            end
        end
        if n > 0 then
            sellMap[e.name] = n
            total = total + n
            table.insert(detail, { name = e.name, rarity = e.rarity, fav = false, count = n })
        end
    end
    Fn.logToFile("Sell: total=" .. tostring(total) .. " keep=" .. tostring(keep) .. " hasForgeKeep=" .. tostring(hasForgeKeep) .. " wantEssence=" .. tostring(wantEssence) .. " wantRune=" .. tostring(wantRune) .. " wantQuest=" .. tostring(wantQuest) .. " wantConsumables=" .. tostring(wantConsumables))
    if total == 0 and not wantEssence and not wantRune and not wantQuest and not wantConsumables and not canUiOre then
        print("[ForgeMS][Sell] nothing to sell (total=0)")
        setStatus(Fn.L("noSellItems"))
        lastSellInfo.state = "none"
        lastSellInfo.at = os.clock()
        return
    end
    if total > 0 then
        setStatus(Fn.L("selling"))
    end
    -- 1) ลอง remote ขายไม่ต้องเปิด UI ก่อน (ถ้าใช้ได้จะขายตามจำนวนที่หัก keep แล้ว)
    local soldRemote = false
    local sellTimedOut = false
    local uiSoldAny = false
    local oreBefore = stashCounts and stashCounts.Ore or nil
    local function resultFail(okCall, res)
        if not okCall or res == false then return true end
        if type(res) == "table" then
            if res.success == false or res.ok == false or res.error ~= nil then return true end
        end
        return false
    end
    local function verifySold(label)
        task.wait(1.5)
        local after = stash.counts()
        local oreAfter = after and after.Ore or nil
        local decreased = (oreBefore ~= nil and oreAfter ~= nil and oreAfter < oreBefore)
        print(("[ForgeMS][SellVerify] %s oreBefore=%s oreAfter=%s decreased=%s"):format(
            label, tostring(oreBefore), tostring(oreAfter), tostring(decreased)))
        if oreBefore == nil or oreAfter == nil then return nil end
        return decreased
    end
    local function acceptResult(label, okCall, res, verify)
        -- log ไว้ไล่บั๊ก: ดูว่าเราส่งอะไรไปขาย และเกมตอบอะไรกลับมา
        local okJson, text = pcall(function()
            local http = game:GetService("HttpService")
            return "send=" .. http:JSONEncode(sellMap) .. " reply=" .. http:JSONEncode({ res })
        end)
        print("[ForgeMS][SellReply]", label, "ok=" .. tostring(okCall), okJson and text or tostring(res))
        local failed = resultFail(okCall, res)
        -- remote ตอบ nil/true แต่ Stash ยืนยันว่าไม่ลดลง = ขายไม่สำเร็จจริง ให้ fallback ตัวถัดไปลอง (เดิมทิ้งค่า verify ไป)
        -- ถ้าเกมตอบว่า Resolved (server ทำเสร็จแล้ว) ให้เชื่อคำตอบนั้น
        -- เพราะจำนวนแร่ใน Stash อัปเดตช้า ถ้าเชื่อ Stash จะคิดว่าขายไม่ติดแล้วยิงซ้ำ
        local resolved = type(res) == "table" and res._status == "Resolved"
        if not failed and verify == false and not resolved then
            failed = true
        end
        if failed then
            if (not okCall) and res == "timeout" then sellTimedOut = true end
            return false
        end
        -- remote ตอบว่าสำเร็จแล้ว = ถือว่าขายแล้ว ห้ามยิง fallback ซ้ำ (แม้ Stash UI จะอัปเดตช้า)
        soldRemote = true
        print(("[ForgeMS][%s] sold %d items (verify=%s)"):format(label, total, tostring(verify)))
        return true
    end
    -- fallback ที่ส่งแค่ชื่อ/GUID ขายทั้ง stack: ใช้ได้เฉพาะเมื่อไม่มีการกันของ (keep=0 และไม่มีการกันแร่ให้ forge)
    local keepSafeFallback = (keep == 0 and not hasForgeKeep)
    if total > 0 and alive then
        local okRemote, remote = pcall(Fn.getRemote, "InventoryService", "SellAnywhere")
        if okRemote and remote then
            local ok, res = invokeWithTimeout(remote, CFG.sellTimeout, sellMap)
            local verify = nil
            if not resultFail(ok, res) then verify = verifySold("SellAnywhere map") end
            acceptResult("SellAnywhere", ok, res, verify)
            -- ลองส่งเป็น list ชื่อแร่ (ขายทุกชิ้นของชื่อที่ส่ง) ถ้าแบบ map ไม่ผ่าน — เฉพาะตอนไม่กันของ
            if not soldRemote and not sellTimedOut and keepSafeFallback and alive then
                local names = {}
                for _, d in ipairs(detail) do names[#names + 1] = d.name end
                local okN, resN = invokeWithTimeout(remote, CFG.sellTimeout, names)
                local verifyN = nil
                if not resultFail(okN, resN) then verifyN = verifySold("SellAnywhere list") end
                acceptResult("SellAnywhere-list", okN, resN, verifyN)
            end
            -- ลองส่ง list ของ GUID (ถ้าอ่านได้) — ข้าม Fav แล้ว — เฉพาะตอนไม่กันของ
            if not soldRemote and not sellTimedOut and keepSafeFallback and #guidList > 0 and alive then
                local okG, resG = invokeWithTimeout(remote, CFG.sellTimeout, guidList)
                local verifyG = nil
                if not resultFail(okG, resG) then verifyG = verifySold("SellAnywhere guid") end
                acceptResult("SellAnywhere-guid", okG, resG, verifyG)
            end
        else
            print("[ForgeMS][SellAnywhere] remote not found -> try Sell / SellMisc")
        end
        -- ทางสำรอง: ลอง InventoryService.RF.Sell แล้ว SellMisc (ถ้ามี) — ส่ง sellMap ที่หัก keep แล้ว
        if not soldRemote and not sellTimedOut and alive then
            for _, rfName in ipairs({ "Sell", "SellMisc" }) do
                if soldRemote or sellTimedOut or not alive then break end
                local okR, remoteR = pcall(Fn.getRemote, "InventoryService", rfName)
                if okR and remoteR then
                    local ok2, res2 = invokeWithTimeout(remoteR, CFG.sellTimeout, sellMap)
                    local verify2 = nil
                    if not resultFail(ok2, res2) then verify2 = verifySold(rfName) end
                    if acceptResult(rfName, ok2, res2, verify2) then break end
                else
                    print(("[ForgeMS][%s] remote not found"):format(rfName))
                end
            end
        end
    end
    -- 2) ขาย Essence / Rune / Quest / Consumables ผ่าน UI (แท็บในหน้า sell)
    local uiCats = {}
    if wantEssence then uiCats[#uiCats + 1] = "Essence" end
    if wantRune then uiCats[#uiCats + 1] = "Rune" end
    if wantQuest then uiCats[#uiCats + 1] = "Quest" end
    if wantConsumables then uiCats[#uiCats + 1] = "Consumables" end
    if #uiCats > 0 and alive then
        sellRunning = true
        local okUi, resUi = pcall(sellUi.sell, uiCats)
        sellRunning = false
        if okUi and type(resUi) == "table" then
            local parts = {}
            for _, cat in ipairs(uiCats) do
                if resUi[cat] then uiSoldAny = true end
                parts[#parts + 1] = cat .. "=" .. tostring(resUi[cat])
            end
            print("[ForgeMS][SellUI] " .. table.concat(parts, " "))
        elseif not okUi then
            print("[ForgeMS][SellUI] error: " .. tostring(resUi))
        end
    end
    -- 3) สรุปผลรอบขาย
    if soldRemote or uiSoldAny then
        Fn.logToFile("Sell: finished soldRemote=" .. tostring(soldRemote) .. " uiSold=" .. tostring(uiSoldAny) .. " total=" .. tostring(total))
        setStatus(Fn.L("sold"))
        lastSellInfo.state = "ok"
        lastSellInfo.items = total
        lastSellInfo.reasonKey = nil
        lastSellInfo.at = os.clock()
    elseif sellTimedOut then
        print("[ForgeMS][Sell] sell remote timed out, skip this round")
        Fn.logToFile("Sell: timeout total=" .. tostring(total))
        setStatus(Fn.L("sellUiMissing"))
        lastSellInfo.state = "fail"
        lastSellInfo.items = 0
        lastSellInfo.reasonKey = "sellUiMissing"
        lastSellInfo.at = os.clock()
    elseif total > 0 or wantEssence or wantRune or wantQuest or wantConsumables then
        print("[ForgeMS][Sell] sell failed (remote unavailable or rejected), skip")
        Fn.logToFile("Sell: failed total=" .. tostring(total))
        setStatus(Fn.L("sellUiMissing"))
        lastSellInfo.state = "fail"
        lastSellInfo.items = 0
        lastSellInfo.reasonKey = "sellUiMissing"
        lastSellInfo.at = os.clock()
    else
        setStatus(Fn.L("noSellItems"))
        lastSellInfo.state = "none"
        lastSellInfo.items = 0
        lastSellInfo.reasonKey = nil
        lastSellInfo.at = os.clock()
    end
    end)
    sellRunning = false
    sellBusy = false
    if not okRun then
        print("[ForgeMS][Sell] error: " .. tostring(errRun))
        Fn.logToFile("Sell: ERROR " .. tostring(errRun))
        lastSellInfo.state = "fail"
        lastSellInfo.items = 0
        lastSellInfo.reasonKey = "sellError"
        lastSellInfo.at = os.clock()
    end
end

------------------------------------------------------------
-- 7) ลูปหลัก / main loop
------------------------------------------------------------
local refreshUI
local watchdogId = 0
local miningRunId = 0

function Fn.startMining()
    if CFG.mining then return end
    CFG.mining = true
    miningRunId = miningRunId + 1
    local myRun = miningRunId
    refreshUI()
    Fn.markProgress()
    abortRock = false
    Fn.autoLoadIndex() -- โหลดรายชื่อแร่/หินจาก Index ให้เอง (มี cooldown)
    -- watchdog: ไม่ขยับ/ตีไม่โดนนานเกิน CFG.watchdogSeconds ในโหมดขุดหิน = สั่งเลิกหินก้อนนี้ (กันยืนนิ่งค้าง)
    watchdogId = watchdogId + 1
    local myId = watchdogId
    task.spawn(function()
        while alive and CFG.mining and myId == watchdogId do
            task.wait(1)
            if CFG.mining and CFG.mode ~= "mob" and os.clock() - lastProgress > CFG.watchdogSeconds then
                print(("[ForgeMS][Watchdog] no progress %.0fs -> abort current rock"):format(os.clock() - lastProgress))
                setStatus(Fn.L("unstuck"))
                abortRock = true
                critFn = nil
                Fn.markProgress()
            end
        end
    end)
    task.spawn(function()
        while alive and CFG.mining and myRun == miningRunId do
          local ok, err = pcall(function()
            if myRun ~= miningRunId then return end
            if Fn.addonBusy() then
                Fn.markProgress()
                task.wait(0.2)
                return
            end
            -- parry กำลังสลับมือไปอาวุธ (เปิด equipWeapon ไว้) รอมันสลับกลับก่อน ไม่แย่งหยิบ
            if os.clock() < Addons.toolSwapUntil then
                Fn.markProgress()
                task.wait(0.1)
                return
            end
            loadout.applyForMode(CFG.mode)
            local tool = Fn.ensureModeTool()
            if not tool then
                setStatus(Fn.L(CFG.mode == "mob" and "noWeapon" or "noTool"))
                Fn.markProgress() -- ไม่มีของในมือ = รอผู้ใช้ ไม่ใช่ค้าง
                task.wait(1)
            elseif CFG.mode == "mob" then
                Fn.scanMonsters()
                local mob = Fn.findMonster()
                if not mob then
                    setStatus(Fn.L("noMob"))
                    Fn.markProgress()
                    lastMobScan = 0
                    task.wait(1)
                else
                    Fn.attackMonster(mob)
                end
            else
                Fn.scanRocks()
                local rock = Fn.findRock()
                if not rock then
                    -- แยกให้เห็นว่ายืนรอเพราะไม่มีหินเลย หรือเพราะหินที่เหลือถูกข้ามอยู่
                    local anySkipped = false
                    for _, t in pairs(skipped) do
                        if t > os.clock() then anySkipped = true; break end
                    end
                    setStatus(Fn.L(anySkipped and "noRockSkipped" or "noRock"))
                    Fn.markProgress() -- รอหินรีเกิดคือรอปกติ ไม่ใช่ค้าง
                    -- รีสแกนถี่ขึ้นตอนไม่มีหิน แต่ไม่ rebuild rockCache ทุก 0.3 วิ (เดิม lastScan=0 = สแกนเต็มทุก loop)
                    lastScan = math.min(lastScan, os.clock() - math.max(0, (CFG.scanInterval or 5) - 1.5))
                    task.wait(0.3)
                else
                    local done = Fn.mineRock(rock, tool)
                    if done then lastScan = 0 end
                end
            end
          end)
          if not ok then
            print("[ForgeMS] loop error recovered: " .. tostring(err))
            critFn = nil
            task.wait(1)
          end
        end
        if alive then setStatus(Fn.L("idle")) end
    end)
end

function Fn.stopMining()
    CFG.mining = false
    miningRunId = miningRunId + 1
    Fn.releaseHover()
    if refreshUI then refreshUI() end
end

Boot.advance(35)
------------------------------------------------------------
-- 8) เมนู / menu
------------------------------------------------------------
local CONFIG_DIR = "Garnt"
local CONFIG_FILE = CONFIG_DIR .. "/ForgeMineSell_config.json"
local LEGACY_CONFIG_FILE = "ForgeMineSell_config.json" -- ตำแหน่งเดิม (root workspace) ใช้ย้ายค่า + fallback

-- เช็คว่า executor รองรับ folder ไหม แล้วสร้าง folder Garnt ถ้ายังไม่มี
function Fn.configPath()
    if makefolder and isfolder then
        pcall(function()
            if not isfolder(CONFIG_DIR) then makefolder(CONFIG_DIR) end
        end)
        if isfolder(CONFIG_DIR) then return CONFIG_FILE end
    end
    return LEGACY_CONFIG_FILE
end

function Fn.setToArray(t)
    local out = {}
    for k, v in pairs(t) do
        if v then table.insert(out, k) end
    end
    table.sort(out)
    return out
end

function Fn.arrayToSet(arr, target)
    for k in pairs(target) do target[k] = nil end
    if type(arr) == "table" then
        for _, v in ipairs(arr) do
            if type(v) == "string" and v ~= "" then target[v] = true end
        end
    end
end

local function saveConfig()
    if not writefile then return end
    pcall(function()
        local data = {
            lang = CFG.lang,
            tweenSpeed = CFG.tweenSpeed,
            autoSell = CFG.autoSell,
            sellInterval = CFG.sellInterval,
            hitDelay = CFG.hitDelay,
            frostboundAutoRetry = CFG.frostboundAutoRetry,
            autoRerollRace = CFG.autoRerollRace,
            raceTargets = CFG.raceTargets,
            sellEssence = CFG.sellEssence,
            sellRune = CFG.sellRune,
            sellQuest = CFG.sellQuest,
            sellConsumables = CFG.sellConsumables,
            keepOre = CFG.keepOre,
            hitCrit = CFG.hitCrit,
            mode = CFG.mode,
            areas = Fn.setToArray(selectedAreas),
            ores = Fn.setToArray(selectedOres),
            skipRocks = Fn.setToArray(selectedSkipRocks),
            monsters = Fn.setToArray(selectedMobs),
            mobAreas = Fn.setToArray(selectedMobAreas),
            sellRarities = Fn.setToArray(selectedSellRarities),
            mineLoadout = CFG.mineLoadout,
            mobLoadout = CFG.mobLoadout,
            attackSide = CFG.attackSide,
            attackOffsetX = CFG.attackOffsetX,
            attackOffsetY = CFG.attackOffsetY,
            attackOffsetZ = CFG.attackOffsetZ,
            autoDungeon = CFG.autoDungeon,
            autoRaid = CFG.autoRaid,
            autoAbyss = CFG.autoAbyss,
            autoFrostbound = CFG.autoFrostbound,
            autoMulti = CFG.autoMulti,
            multiAbyssMin = CFG.multiAbyssMin,
            multiDungeonMin = CFG.multiDungeonMin,
            raidAutoRetry = CFG.raidAutoRetry,
            frostboundDifficulty = CFG.frostboundDifficulty,
            frostboundPartySize = CFG.frostboundPartySize,
            frostboundSleighRadius = CFG.frostboundSleighRadius,
            raidMode = CFG.raidMode,
            dungeonIndex = CFG.dungeonIndex,
            dungeonTier = CFG.dungeonTier,
            dungeonDelay = CFG.dungeonDelay,
            dungeonStay = CFG.dungeonStay,
            raidDelay = CFG.raidDelay,
            raidMaxSec = CFG.raidMaxSec,
            raidDiff = CFG.raidDiff,
            raidSize = CFG.raidSize,
            abyssDiff = CFG.abyssDiff,
            abyssSize = CFG.abyssSize,
            noclip = CFG.noclip,
            loaderUrl = CFG.loaderUrl,
        }
        -- ค่าของ addon (parry/boss/comet) เซฟรวมในไฟล์นี้ไฟล์เดียว
        -- addon ที่ยังไม่ได้ลงทะเบียน (ยังไม่โหลด) ให้คงค่าที่อ่านมาไว้ ไม่ให้หาย
        local addons = {}
        for k, v in pairs(Addons.loaded) do addons[k] = v end
        for k, v in pairs(Addons.cfg) do addons[k] = v end
        data.uiTheme = CFG.uiTheme
        data.uiThemeMigrated = true
        data.uiOpacity = CFG.uiOpacity
        data.addons = addons
        writefile(Fn.configPath(), HttpService:JSONEncode(data))
    end)
end

local function loadConfig()
    -- หาไฟล์ใหม่ก่อน ไม่มีค่อยดูไฟล์เก่าที่ root (ย้ายค่าให้ครั้งแรก)
    local path = Fn.configPath()
    local migratedTheme = false
    if not (isfile and readfile and isfile(path)) then
        if path ~= LEGACY_CONFIG_FILE and isfile(LEGACY_CONFIG_FILE) then
            path = LEGACY_CONFIG_FILE
        else
            Addons.firstRun = true
            return
        end
    end
    pcall(function()
        local data = HttpService:JSONDecode(readfile(path))
        if type(data) ~= "table" then return end
        if data.lang == "TH" or data.lang == "EN" then CFG.lang = data.lang end
        if type(data.tweenSpeed) == "number" then CFG.tweenSpeed = math.clamp(data.tweenSpeed, 1, 100) end
        if type(data.autoSell) == "boolean" then CFG.autoSell = data.autoSell end
        if type(data.sellInterval) == "number" then CFG.sellInterval = math.clamp(math.floor(data.sellInterval), 1, 180) end
        if type(data.hitDelay) == "number" then CFG.hitDelay = math.clamp(data.hitDelay, 0, 2) end
        if type(data.frostboundAutoRetry) == "boolean" then CFG.frostboundAutoRetry = data.frostboundAutoRetry end
        if type(data.autoRerollRace) == "boolean" then CFG.autoRerollRace = data.autoRerollRace end
        if data.raceTargets then
            CFG.raceTargets = {}
            if type(data.raceTargets) == "table" then
                for _, v in ipairs(data.raceTargets) do
                    if type(v) == "string" and v ~= "" then CFG.raceTargets[#CFG.raceTargets + 1] = v end
                end
            end
        end
        if type(data.sellEssence) == "boolean" then CFG.sellEssence = data.sellEssence end
        if type(data.sellRune) == "boolean" then CFG.sellRune = data.sellRune end
        if type(data.sellQuest) == "boolean" then CFG.sellQuest = data.sellQuest end
        if type(data.sellConsumables) == "boolean" then CFG.sellConsumables = data.sellConsumables end
        if type(data.keepOre) == "number" then CFG.keepOre = math.clamp(math.floor(data.keepOre), 0, 999999) end
        if type(data.hitCrit) == "boolean" then CFG.hitCrit = data.hitCrit end
        if data.mode == "mine" or data.mode == "mob" then CFG.mode = data.mode end
        if data.areas then Fn.arrayToSet(data.areas, selectedAreas) end
        if data.ores then Fn.arrayToSet(data.ores, selectedOres) end
        if data.skipRocks then Fn.arrayToSet(data.skipRocks, selectedSkipRocks) end
        if data.monsters then
            Fn.arrayToSet(data.monsters, selectedMobs)
            -- config เก่าเซฟชื่อมีเลขท้าย (a1 a2) แปลงเป็นชื่อรวม (a) ให้ตรงกับลิสต์ใหม่
            local merged = {}
            for n in pairs(selectedMobs) do merged[Fn.mobBaseName(n)] = true end
            selectedMobs = merged
        end
        if data.mobAreas then Fn.arrayToSet(data.mobAreas, selectedMobAreas) end
        if data.sellRarities then Fn.arrayToSet(data.sellRarities, selectedSellRarities) end
        if type(data.autoDungeon) == "boolean" then CFG.autoDungeon = data.autoDungeon end
        if type(data.autoRaid) == "boolean" then CFG.autoRaid = data.autoRaid end
        if type(data.autoAbyss) == "boolean" then CFG.autoAbyss = data.autoAbyss end
        if type(data.autoFrostbound) == "boolean" then CFG.autoFrostbound = data.autoFrostbound end
        if type(data.autoMulti) == "boolean" then CFG.autoMulti = data.autoMulti end
        if type(data.multiAbyssMin) == "number" then CFG.multiAbyssMin = math.clamp(math.floor(data.multiAbyssMin), 1, 180) end
        if type(data.multiDungeonMin) == "number" then CFG.multiDungeonMin = math.clamp(math.floor(data.multiDungeonMin), 1, 180) end
        if type(data.raidAutoRetry) == "boolean" then CFG.raidAutoRetry = data.raidAutoRetry end
        if type(data.frostboundDifficulty) == "number" then CFG.frostboundDifficulty = math.clamp(math.floor(data.frostboundDifficulty), 1, 2) end
        if type(data.frostboundPartySize) == "number" then CFG.frostboundPartySize = math.clamp(math.floor(data.frostboundPartySize), 1, 4) end
        if type(data.frostboundSleighRadius) == "number" then CFG.frostboundSleighRadius = math.clamp(math.floor(data.frostboundSleighRadius), 1, 10) end
        if data.raidMode == "Raid" or data.raidMode == "Abyss" then CFG.raidMode = data.raidMode end
        if type(data.dungeonIndex) == "number" then CFG.dungeonIndex = math.clamp(math.floor(data.dungeonIndex), 1,2) end
        if type(data.dungeonTier) == "number" then CFG.dungeonTier = math.clamp(math.floor(data.dungeonTier), 1, 10) end
        if type(data.dungeonDelay) == "number" then CFG.dungeonDelay = math.clamp(math.floor(data.dungeonDelay), 3, 120) end
        if type(data.dungeonStay) == "number" then CFG.dungeonStay = math.clamp(math.floor(data.dungeonStay), 5, 600) end
        if type(data.raidDelay) == "number" then CFG.raidDelay = math.clamp(math.floor(data.raidDelay), 3, 120) end
        if type(data.raidMaxSec) == "number" then CFG.raidMaxSec = math.clamp(math.floor(data.raidMaxSec), 30, 1800) end
        if type(data.raidDiff) == "number" then CFG.raidDiff = math.clamp(math.floor(data.raidDiff), 1, 5) end
        if type(data.raidSize) == "number" then CFG.raidSize = math.clamp(math.floor(data.raidSize), 1, 4) end
        if type(data.abyssDiff) == "number" then CFG.abyssDiff = math.clamp(math.floor(data.abyssDiff), 1, 15) end
        if type(data.abyssSize) == "number" then CFG.abyssSize = math.clamp(math.floor(data.abyssSize), 1, 4) end
        if type(data.noclip) == "boolean" then CFG.noclip = data.noclip end
        if type(data.mineLoadout) == "number" then CFG.mineLoadout = math.clamp(math.floor(data.mineLoadout), 0, 6) end
        if type(data.mobLoadout) == "number" then CFG.mobLoadout = math.clamp(math.floor(data.mobLoadout), 0, 6) end
        if data.attackSide == "top" or data.attackSide == "side" or data.attackSide == "bottom" then CFG.attackSide = data.attackSide end
        if type(data.attackOffsetX) == "number" then CFG.attackOffsetX = math.clamp(math.floor(data.attackOffsetX), -50, 50) end
        if type(data.attackOffsetY) == "number" then CFG.attackOffsetY = math.clamp(math.floor(data.attackOffsetY), -50, 50) end
        if type(data.attackOffsetZ) == "number" then CFG.attackOffsetZ = math.clamp(math.floor(data.attackOffsetZ), -50, 50) end
        if data.uiThemeMigrated == true and type(data.uiTheme) == "string" then
            CFG.uiTheme = data.uiTheme
        else
            CFG.uiTheme = "Dark Red"
            migratedTheme = true
        end
        if type(data.uiOpacity) == "number" then CFG.uiOpacity = math.clamp(data.uiOpacity, 0, 0.8) end
        if type(data.loaderUrl) == "string" then CFG.loaderUrl = data.loaderUrl:sub(1, 500) end
        if type(data.addons) == "table" then Addons.loaded = data.addons end
    end)
    -- บันทึกการย้ายธีมครั้งเดียว เพื่อไม่ทับธีมที่เลือกเองในการรันถัดไป
    if migratedTheme or (path == LEGACY_CONFIG_FILE and Fn.configPath() ~= LEGACY_CONFIG_FILE) then
        saveConfig()
    end
end

Addons.save = saveConfig
-- addon เรียกอ่านค่าของตัวเอง: เอาจากไฟล์รวมก่อน ไม่มีค่อยลองไฟล์แยกเก่า (ย้ายค่าจากเวอร์ชันก่อน)
function Addons.readSection(name, oldFile)
    -- รันครั้งแรก: ไม่โหลดค่าเก่า ทุกฟีเจอร์เริ่มปิดทั้งหมด
    if Addons.firstRun then return nil end
    local s = Addons.loaded[name]
    if type(s) == "table" then return s end
    if oldFile and isfile and readfile and isfile(oldFile) then
        local ok, d = pcall(function() return HttpService:JSONDecode(readfile(oldFile)) end)
        if ok and type(d) == "table" then return d end
    end
    return nil
end

-- เกาะ 1-4 ที่ใช้กับ remote ย้ายเกาะ (ชื่อเกาะจากไฟล์บันทึก remote ย้ายเกาะ)
Addons.ISLANDS = {
    { num = 1, name = "Stonewake's Cross", labelKey = "islandBtn1" },
    { num = 2, name = "Forgotten Kingdom", labelKey = "islandBtn2" },
    { num = 3, name = "Frostspire Expanse", labelKey = "islandBtn3" },
    { num = 4, name = "Crimson Sakura Isles", labelKey = "islandBtn4" },
}

-- ย้ายเกาะ 1-4: วางประตูวาร์ปก่อน (PortalTool) -> ถามรายชื่อเซิร์ฟเวอร์ -> สั่งย้ายเกาะ
-- opts.requireQueue = true: ต้องสั่งให้สคริปต์รันต่อหลังย้ายเกาะได้ก่อน ไม่งั้นไม่ย้าย (Auto Boss ใช้)
-- คืน ok, reasonKey (key ในระบบภาษา)
Addons.travelToIsland = function(num, opts)
    local island = Addons.ISLANDS[num]
    if not island then return false, "islandFailed" end
    opts = opts or {}

    local resumeQueued = false
    local hasQueue = type(queue_on_teleport) == "function"
    local url = tostring(CFG.loaderUrl or ""):gsub("^%s+", ""):gsub("%s+$", "")
    if hasQueue and url ~= "" then
        -- กันเครื่องหมายคำพูด/แบ็กสแลชในลิงก์ทำให้โค้ดที่ส่งต่อพัง
        local safe = url:gsub("\\", "\\\\"):gsub('"', '\\"')
        local okQ = pcall(queue_on_teleport, string.format('loadstring(game:HttpGet("%s"))()', safe))
        resumeQueued = okQ
    end
    if opts.requireQueue and not resumeQueued then
        if not hasQueue then return false, "bossTravelNoApi" end
        return false, "bossTravelNoQueue"
    end

    local toolRF = Fn.getRemote("ToolService", "ToolActivated")
    if not toolRF then return false, "islandPortalMissing" end
    local tpRF = Fn.getRemote("PortalService", "TeleportToIsland")
    if not tpRF then return false, "islandMissing" end

    -- ข้อ 1: ต้องวางประตูวาร์ปก่อน ถึงจะย้ายเกาะได้
    local okTool = invokeWithTimeout(toolRF, 8, "PortalTool")
    if not okTool then return false, "islandPortalFailed" end
    task.wait(0.4)
    if not alive then return false, "islandFailed" end

    -- ข้อ 2: ขอรายชื่อเซิร์ฟเวอร์ของเกาะปลายทาง (ถ้าไม่มี remote ข้ามได้)
    local serversRF = Fn.getRemote("ServerBrowserService", "GetServers")
    if serversRF then pcall(invokeWithTimeout, serversRF, 5, island.name) end
    if not alive then return false, "islandFailed" end

    -- ข้อ 3: สั่งย้ายเกาะ
    local okTp, res = invokeWithTimeout(tpRF, 8, island.name)
    local accepted = okTp and (res == true or (type(res) == "table" and res[1] == true))
    if not accepted then return false, "islandFailed" end
    return true, resumeQueued and "islandAccepted" or "islandAcceptedNoResume"
end

loadConfig()
Boot.setTitle(Fn.L("loadingScript"))
Boot.failureTitle = Fn.L("scriptLoadFailed")
Boot.advance(40)

local uiRefs = {
    modeDrops = {},
    langDrops = {},
    mineLoadoutDrops = {},
    mobLoadoutDrops = {},
    startButtons = {},
    statusLabels = {},
    optionCache = {},
    loc = {},
}

function Fn.buildGui()
local syncToggle, syncInput
local ForgeUI = (function()
    local ForgeUI = {}
    local TweenService = game:GetService("TweenService")
    local UIS = game:GetService("UserInputService")
    local RunService = game:GetService("RunService")
    local Players = game:GetService("Players")
    local GuiService = game:GetService("GuiService")
    local LocalPlayer = Players.LocalPlayer

    local TOUCH = UIS.TouchEnabled
    local F_BODY = Enum.Font.Gotham
    local F_MED = Enum.Font.GothamMedium
    local F_BOLD = Enum.Font.GothamBold

    local THEME = {
        bg = Color3.fromRGB(10, 10, 12),
        bgT = 0,
        card = Color3.fromRGB(18, 18, 21),
        cardT = 0,
        field = Color3.fromRGB(24, 24, 28),
        fieldT = 0,
        fieldHover = Color3.fromRGB(36, 36, 42),
        border = Color3.fromRGB(34, 34, 40),
        borderT = 0.5,
        text = Color3.fromRGB(245, 245, 247),
        muted = Color3.fromRGB(138, 138, 148),
        accent = Color3.fromRGB(255, 255, 255),
        accentBg = Color3.fromRGB(255, 255, 255),
        accentT = 0,
        accentText = Color3.fromRGB(16, 16, 19),
        knobOff = Color3.fromRGB(150, 150, 160),
        tabBar = Color3.fromRGB(16, 16, 19),
        tabSel = Color3.fromRGB(30, 30, 36),
        divider = Color3.fromRGB(34, 34, 40),
    }

    -- ลงสีตาม config ก่อนสร้าง UI เพื่อไม่ให้สีที่ซ้ำกันใน Aether ถูกย้ายผิดบทบาท
    local THEME_PRESETS = {
        Aether = { bg = { 10, 10, 12 }, card = { 18, 18, 21 }, field = { 24, 24, 28 }, fieldHover = { 36, 36, 42 }, border = { 34, 34, 40 }, text = { 245, 245, 247 }, muted = { 138, 138, 148 }, accent = { 255, 255, 255 }, accentBg = { 255, 255, 255 }, accentText = { 16, 16, 19 }, tabBar = { 16, 16, 19 }, tabSel = { 30, 30, 36 }, divider = { 34, 34, 40 }, knobOff = { 150, 150, 160 } },
        Light = { bg = { 238, 241, 247 }, card = { 252, 253, 255 }, field = { 242, 244, 249 }, fieldHover = { 226, 233, 250 }, border = { 214, 221, 235 }, text = { 30, 41, 66 }, muted = { 106, 118, 140 }, accent = { 66, 111, 227 }, accentBg = { 66, 111, 227 }, accentText = { 255, 255, 255 }, tabBar = { 224, 231, 248 }, tabSel = { 255, 255, 255 }, divider = { 214, 221, 235 }, knobOff = { 160, 170, 190 } },
        Midnight = { bg = { 9, 14, 28 }, card = { 17, 25, 44 }, field = { 13, 20, 36 }, fieldHover = { 27, 38, 66 }, border = { 34, 48, 80 }, text = { 228, 238, 255 }, muted = { 124, 146, 184 }, accent = { 96, 165, 250 }, accentBg = { 96, 165, 250 }, accentText = { 9, 14, 28 }, tabBar = { 14, 21, 38 }, tabSel = { 28, 40, 68 }, divider = { 34, 48, 80 }, knobOff = { 140, 162, 200 } },
        Emerald = { bg = { 8, 17, 13 }, card = { 15, 28, 22 }, field = { 11, 22, 18 }, fieldHover = { 24, 44, 35 }, border = { 30, 56, 45 }, text = { 224, 243, 234 }, muted = { 124, 156, 142 }, accent = { 52, 211, 153 }, accentBg = { 52, 211, 153 }, accentText = { 8, 17, 13 }, tabBar = { 13, 24, 19 }, tabSel = { 25, 46, 37 }, divider = { 30, 56, 45 }, knobOff = { 136, 176, 158 } },
        Sakura = { bg = { 21, 13, 19 }, card = { 34, 23, 31 }, field = { 26, 17, 24 }, fieldHover = { 51, 33, 45 }, border = { 64, 43, 56 }, text = { 255, 234, 243 }, muted = { 170, 138, 153 }, accent = { 244, 114, 182 }, accentBg = { 244, 114, 182 }, accentText = { 21, 13, 19 }, tabBar = { 29, 19, 27 }, tabSel = { 54, 35, 47 }, divider = { 64, 43, 56 }, knobOff = { 188, 158, 172 } },
        ["Dark Red"] = { bg = { 18, 7, 9 }, card = { 28, 12, 15 }, field = { 36, 16, 19 }, fieldHover = { 48, 22, 26 }, border = { 64, 26, 30 }, text = { 247, 235, 236 }, muted = { 168, 128, 133 }, accent = { 214, 48, 64 }, accentBg = { 214, 48, 64 }, accentText = { 255, 255, 255 }, tabBar = { 14, 6, 8 }, tabSel = { 46, 18, 22 }, divider = { 64, 26, 30 }, knobOff = { 150, 120, 124 } },
    }
    do
        local initial = THEME_PRESETS[CFG.uiTheme or "Dark Red"] or THEME_PRESETS["Dark Red"]
        for key, color in pairs(initial) do THEME[key] = Color3.fromRGB(color[1], color[2], color[3]) end
    end

    local function new(cls, props, parent): any
        local inst: any = Instance.new(cls)
        for k, v in pairs(props or {}) do
            inst[k] = v
        end
        if parent then inst.Parent = parent end
        if Boot.loading then Boot.instances[#Boot.instances + 1] = inst end
        Boot.checkpoint()
        return inst
    end

    local function addCorner(inst, r)
        return new("UICorner", { CornerRadius = UDim.new(0, r) }, inst)
    end

    local function addBorder(inst, transparency, thickness, color)
        return new("UIStroke", {
            Color = color or THEME.border,
            Thickness = thickness or 1,
            Transparency = transparency or 0.5,
        }, inst)
    end

    local function addPadding(inst, top, bottom, left, right)
        return new("UIPadding", {
            PaddingTop = UDim.new(0, top),
            PaddingBottom = UDim.new(0, bottom),
            PaddingLeft = UDim.new(0, left),
            PaddingRight = UDim.new(0, right),
        }, inst)
    end

    local function controlH()
        return TOUCH and 52 or 40
    end

    local function bodySize()
        return TOUCH and 16 or 15
    end

    local function descSize()
        return TOUCH and 16 or 13
    end

    local function noneText()
        return (CFG.lang == "EN") and "Not selected" or "ยังไม่ได้เลือก"
    end

    local function tr(en, th)
        return (CFG.lang == "EN") and en or th
    end

    ------------------------------------------------------------------
    -- Card builder: 1 การตั้งค่า = 1 การ์ด (หัวข้อ + คำอธิบาย + ตัวควบคุม)
    ------------------------------------------------------------------
    local function buildCard(sec, o, mode)
        local p = sec.pending
        sec.pending = nil
        local title = (p and p._getHeader()) or (o and o.Name) or ""
        local desc = (p and p._getBody()) or ""

        local card = new("Frame", {
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundColor3 = THEME.card,
            BackgroundTransparency = THEME.cardT,
            BorderSizePixel = 0,
            ZIndex = 1,
            ClipsDescendants = false,
        })
        addCorner(card, 10)
        addBorder(card, THEME.borderT)
        addPadding(card, 16, 16, 16, 16)
        if mode ~= "toggle" then
            new("UIListLayout", {
                FillDirection = Enum.FillDirection.Vertical,
                SortOrder = Enum.SortOrder.LayoutOrder,
                Padding = UDim.new(0, 8),
                HorizontalAlignment = Enum.HorizontalAlignment.Left,
            }, card)
        end

        local textBox = new("Frame", {
            Size = (mode == "toggle") and UDim2.new(1, -(TOUCH and 68 or 58), 0, 0) or UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            LayoutOrder = 1,
        }, card)
        new("UIListLayout", {
            FillDirection = Enum.FillDirection.Vertical,
            SortOrder = Enum.SortOrder.LayoutOrder,
            Padding = UDim.new(0, 4),
            HorizontalAlignment = Enum.HorizontalAlignment.Left,
        }, textBox)

        local titleLabel = new("TextLabel", {
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            Font = F_MED,
            Text = title,
            TextColor3 = THEME.text,
            TextSize = bodySize(),
            TextXAlignment = Enum.TextXAlignment.Left,
            TextWrapped = true,
            LayoutOrder = 1,
        }, textBox)

        local descLabel = new("TextLabel", {
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            Font = F_BODY,
            Text = desc,
            TextColor3 = THEME.muted,
            TextSize = descSize(),
            TextXAlignment = Enum.TextXAlignment.Left,
            TextWrapped = true,
            LayoutOrder = 2,
            Visible = desc ~= "",
        }, textBox)

        local function setTitle(s)
            titleLabel.Text = tostring(s or "")
        end
        local function setDesc(s)
            s = tostring(s or "")
            descLabel.Text = s
            descLabel.Visible = s ~= ""
        end
        if p then p._bind(setTitle, setDesc) end
        if sec and sec.ctx then
            sec.ctx.cards = sec.ctx.cards or {}
            sec.ctx.cards[card] = {
                getTitle = function() return titleLabel.Text end,
                getDesc = function() return descLabel.Text end,
            }
        end
        return card, setTitle, setDesc
    end

    ------------------------------------------------------------------
    -- Section: กลุ่มของการ์ด (Left / Right)
    ------------------------------------------------------------------
    local function newSection(ctx, side)
        local sec = { items = {}, side = side or "Left", pending = nil, ctx = ctx }

        function sec:Header(o)
            local frame = new("TextButton", {
                Name = "ForgeGroupHeader",
                Size = UDim2.new(1, 0, 0, TOUCH and 44 or 36),
                BackgroundTransparency = 1,
                AutoButtonColor = false,
                Text = "",
            })
            local bar = new("Frame", {
                Size = UDim2.fromOffset(4, 14),
                Position = UDim2.new(0, 4, 0.5, 0),
                AnchorPoint = Vector2.new(0, 0.5),
                BackgroundColor3 = THEME.accent,
                BorderSizePixel = 0,
            }, frame)
            addCorner(bar, 999)
            local lbl = new("TextLabel", {
                Size = UDim2.new(1, -50, 1, 0),
                Position = UDim2.new(0, 14, 0, 0),
                BackgroundTransparency = 1,
                Font = F_BOLD,
                Text = string.upper((o and o.Name) or ""),
                TextColor3 = THEME.muted,
                TextSize = TOUCH and 16 or 13,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextYAlignment = Enum.TextYAlignment.Center,
                TextTruncate = Enum.TextTruncate.AtEnd,
            }, frame)
            local chev = new("ImageLabel", {
                Size = UDim2.fromOffset(14, 14),
                Position = UDim2.new(1, -8, 0.5, 0),
                AnchorPoint = Vector2.new(1, 0.5),
                BackgroundTransparency = 1,
                Image = "rbxassetid://10709791437",
                ImageColor3 = THEME.muted,
                Rotation = 180,
            }, frame)
            ctx.groupHeaders = ctx.groupHeaders or {}
            ctx.groupHeaders[frame] = {
                setCollapsed = function(c) chev.Rotation = c and 0 or 180 end,
            }
            sec.items[#sec.items + 1] = frame
            return {
                UpdateName = function(_, s) lbl.Text = string.upper(tostring(s or "")) end,
            }
        end

        function sec:Label(o)
            local frame = new("Frame", {
                Size = UDim2.new(1, 0, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y,
                            BackgroundColor3 = THEME.card,
            BackgroundTransparency = THEME.cardT,
            BorderSizePixel = 0,
        })
            addCorner(frame, 14)
            addBorder(frame, THEME.borderT)
            addPadding(frame, 10, 10, 14, 14)
            local lbl = new("TextLabel", {
                Size = UDim2.new(1, 0, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
                Font = F_BODY,
                Text = (o and o.Text) or "",
                TextColor3 = THEME.text,
                TextSize = descSize() + 1,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextWrapped = true,
            }, frame)
            sec.items[#sec.items + 1] = frame
            return {
                UpdateName = function(_, s) lbl.Text = tostring(s or "") end,
            }
        end

        function sec:Paragraph(o)
            local header = (o and o.Header) or ""
            local body = (o and o.Body) or ""
            local setTitleFn, setDescFn = nil, nil
            local p = {}
            function p._bind(st, sd)
                setTitleFn, setDescFn = st, sd
            end
            function p._getHeader()
                return header
            end
            function p._getBody()
                return body
            end
            function p:UpdateHeader(s)
                header = tostring(s or "")
                if setTitleFn then setTitleFn(header) end
            end
            function p:UpdateBody(s)
                body = tostring(s or "")
                if setDescFn then setDescFn(body) end
            end
            sec.pending = p
            return p
        end

        function sec:Divider()
            local frame = new("Frame", {
                Size = UDim2.new(1, 0, 0, 1),
                BackgroundColor3 = THEME.border,
                BackgroundTransparency = 0.4,
                BorderSizePixel = 0,
            })
            sec.items[#sec.items + 1] = frame
        end

        function sec:Button(o)
            local primary = o and o.Primary
            local btn = new("TextButton", {
                Size = UDim2.new(1, 0, 0, 48),
                BackgroundColor3 = primary and THEME.accentBg or THEME.field,
                BackgroundTransparency = primary and THEME.accentT or THEME.fieldT,
                BorderSizePixel = 0,
                AutoButtonColor = true,
                Font = F_MED,
                Text = (o and o.Name) or "",
                TextColor3 = primary and THEME.accentText or THEME.text,
                TextSize = bodySize(),
                TextTruncate = Enum.TextTruncate.AtEnd,
            })
            addCorner(btn, 10)
            addBorder(btn, THEME.borderT, 1, primary and THEME.accent or THEME.border)
            btn.Activated:Connect(function()
                if o and o.Callback then pcall(o.Callback) end
            end)
            sec.items[#sec.items + 1] = btn
            return {
                UpdateName = function(_, s) btn.Text = tostring(s or "") end,
            }
        end

        function sec:Toggle(o)
            local card, setTitle = buildCard(sec, o, "toggle")
            local state = (o and o.Default) and true or false
            local TW, TH, KW = TOUCH and 46 or 40, TOUCH and 26 or 22, TOUCH and 20 or 16
            local btn = new("TextButton", {
                Size = UDim2.new(0, 56, 0, 44),
                Position = UDim2.new(1, 0, 0.5, 0),
                AnchorPoint = Vector2.new(1, 0.5),
                BackgroundTransparency = 1,
                Text = "",
                AutoButtonColor = false,
                ZIndex = 3,
            }, card)
            local track = new("Frame", {
                Size = UDim2.new(0, TW, 0, TH),
                Position = UDim2.new(0.5, 0, 0.5, 0),
                AnchorPoint = Vector2.new(0.5, 0.5),
                BackgroundColor3 = THEME.fieldHover,
                BackgroundTransparency = 0,
                BorderSizePixel = 0,
            }, btn)
            addCorner(track, TH / 2)
            local knob = new("Frame", {
                Size = UDim2.new(0, KW, 0, KW),
                Position = UDim2.new(0, 3, 0.5, 0),
                AnchorPoint = Vector2.new(0, 0.5),
                BackgroundColor3 = THEME.knobOff,
                BorderSizePixel = 0,
            }, track)
            addCorner(knob, KW / 2)

            local function apply(animate)
                local pos = state and UDim2.new(0, TW - KW - 3, 0.5, 0) or UDim2.new(0, 3, 0.5, 0)
                local tcol = state and THEME.accent or THEME.fieldHover
                local kcol = state and THEME.accentText or THEME.knobOff
                if animate then
                    TweenService:Create(knob, TweenInfo.new(0.12), { Position = pos, BackgroundColor3 = kcol }):Play()
                    TweenService:Create(track, TweenInfo.new(0.12), { BackgroundColor3 = tcol }):Play()
                else
                    knob.Position = pos
                    knob.BackgroundColor3 = kcol
                    track.BackgroundColor3 = tcol
                end
            end
            apply(false)

            local obj = {}
            local function flip()
                state = not state
                apply(true)
                if o and o.Callback then pcall(o.Callback, state) end
            end
            btn.Activated:Connect(flip)
            function obj:GetState()
                return state
            end
            function obj:UpdateState(v)
                state = v and true or false
                apply(false)
            end
            function obj:UpdateName(s)
                setTitle(s)
            end
            sec.items[#sec.items + 1] = card
            return obj
        end

        function sec:Slider(o)
            local card, setTitle = buildCard(sec, o, "block")
            local minV = tonumber(o and o.Minimum) or 0
            local maxV = tonumber(o and o.Maximum) or 100
            if maxV <= minV then maxV = minV + 1 end
            local precision = tonumber(o and o.Precision) or 0
            local value = tonumber(o and o.Default) or minV

            local function roundVal(v)
                v = math.clamp(v, minV, maxV)
                if precision <= 0 then return math.floor(v + 0.5) end
                local m = 10 ^ precision
                return math.floor(v * m + 0.5) / m
            end
            value = roundVal(value)

            local row = new("Frame", {
                Size = UDim2.new(1, 0, 0, TOUCH and 48 or 40),
                BackgroundTransparency = 1,
                LayoutOrder = 2,
            }, card)
            local hit = new("TextButton", {
                Size = UDim2.new(1, -58, 1, 0),
                Position = UDim2.new(0, 0, 0, 0),
                BackgroundTransparency = 1,
                Text = "",
                AutoButtonColor = false,
            }, row)
            local track = new("Frame", {
                Size = UDim2.new(1, -14, 0, 6),
                Position = UDim2.new(0.5, 0, 0.5, 0),
                AnchorPoint = Vector2.new(0.5, 0.5),
                BackgroundColor3 = THEME.field,
                BackgroundTransparency = THEME.fieldT,
                BorderSizePixel = 0,
            }, hit)
            addCorner(track, 3)
            local fill = new("Frame", {
                Size = UDim2.new(0, 0, 1, 0),
                BackgroundColor3 = THEME.accent,
                BorderSizePixel = 0,
            }, track)
            addCorner(fill, 3)
            local knob = new("Frame", {
                Size = UDim2.new(0, 18, 0, 18),
                Position = UDim2.new(0, 0, 0.5, 0),
                AnchorPoint = Vector2.new(0.5, 0.5),
                BackgroundColor3 = THEME.accentText,
                BorderSizePixel = 0,
            }, track)
            addCorner(knob, 9)
            new("UIStroke", { Color = THEME.accent, Thickness = 3 }, knob)
            local valueLabel = new("TextLabel", {
                Size = UDim2.new(0, 50, 0, 28),
                Position = UDim2.new(1, 0, 0.5, 0),
                AnchorPoint = Vector2.new(1, 0.5),
                BackgroundColor3 = THEME.field,
                BackgroundTransparency = THEME.fieldT,
                BorderSizePixel = 0,
                Font = F_MED,
                Text = "",
                TextColor3 = THEME.text,
                TextSize = TOUCH and 16 or 13,
                TextXAlignment = Enum.TextXAlignment.Center,
                TextYAlignment = Enum.TextYAlignment.Center,
            }, row)
            addCorner(valueLabel, 10)

            local function fmt(v)
                if precision <= 0 then return tostring(math.floor(v + 0.5)) end
                return string.format("%." .. tostring(precision) .. "f", v)
            end
            local function applyVisual()
                local rel = (maxV > minV) and ((value - minV) / (maxV - minV)) or 0
                rel = math.clamp(rel, 0, 1)
                fill.Size = UDim2.new(rel, 0, 1, 0)
                knob.Position = UDim2.new(rel, 0, 0.5, 0)
                valueLabel.Text = fmt(value)
            end
            applyVisual()

            local dragging = false
            local function setFromX(px)
                local rel = math.clamp((px - hit.AbsolutePosition.X) / math.max(hit.AbsoluteSize.X, 1), 0, 1)
                local nv = roundVal(minV + rel * (maxV - minV))
                if nv ~= value then
                    value = nv
                    applyVisual()
                    if o and o.Callback then pcall(o.Callback, value) end
                end
            end
            hit.InputBegan:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                    dragging = true
                    setFromX(input.Position.X)
                end
            end)
            sec.ctx.track(UIS.InputChanged:Connect(function(input)
                if not dragging then return end
                if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
                    setFromX(input.Position.X)
                end
            end))
            sec.ctx.track(UIS.InputEnded:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                    dragging = false
                end
            end))

            local obj = {}
            function obj:UpdateValue(v)
                value = roundVal(tonumber(v) or value)
                applyVisual()
            end
            function obj:GetValue()
                return value
            end
            function obj:UpdateName(s)
                setTitle(s)
            end
            sec.items[#sec.items + 1] = card
            return obj
        end

        function sec:Input(o)
            local card, setTitle = buildCard(sec, o, "block")
            local row = new("Frame", {
                Size = UDim2.new(1, 0, 0, controlH()),
                BackgroundColor3 = THEME.field,
                BackgroundTransparency = THEME.fieldT,
                BorderSizePixel = 0,
                LayoutOrder = 2,
            }, card)
            addCorner(row, 10)
            local focusStroke = addBorder(row, THEME.borderT)
            addPadding(row, 0, 0, 12, 12)
            local tb = new("TextBox", {
                Size = UDim2.new(1, 0, 1, 0),
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                ClearTextOnFocus = false,
                Font = F_BODY,
                PlaceholderColor3 = THEME.muted,
                PlaceholderText = (o and o.Placeholder) or "",
                Text = (o and o.Default ~= nil) and tostring(o.Default) or "",
                TextColor3 = THEME.text,
                TextSize = bodySize(),
                TextXAlignment = Enum.TextXAlignment.Left,
                TextYAlignment = Enum.TextYAlignment.Center,
            }, row)

            local filtering = false
            if o and o.AcceptedCharacters then
                tb:GetPropertyChangedSignal("Text"):Connect(function()
                    if filtering then return end
                    local ok, res = pcall(o.AcceptedCharacters, tb.Text)
                    if ok and type(res) == "string" and res ~= tb.Text then
                        filtering = true
                        tb.Text = res
                        filtering = false
                    end
                end)
            end

            tb.Focused:Connect(function()
                focusStroke.Color = THEME.accent
                focusStroke.Transparency = 0
            end)
            local committing = false
            tb.FocusLost:Connect(function()
                focusStroke.Color = THEME.border
                focusStroke.Transparency = THEME.borderT
                if committing then return end
                committing = true
                if o and o.Callback then pcall(o.Callback, tb.Text) end
                committing = false
            end)

            local obj = {}
            function obj:GetInput()
                return tb.Text
            end
            function obj:UpdateText(text)
                tb.Text = tostring(text or "")
            end
            function obj:UpdateName(s)
                setTitle(s)
            end
            function obj:Focus()
                pcall(function() tb:CaptureFocus() end)
            end
            sec.items[#sec.items + 1] = card
            return obj
        end

        function sec:Dropdown(o)
            local card, setTitle = buildCard(sec, o, "block")
            local multi = (o and o.Multi) and true or false
            local search = (o and o.Search) and true or false
            local options = {}
            local optSet = {}
            local selectedValue = ""
            local selectedSet = {}
            local obj = { Settings = { Name = (o and o.Name) or "" } }

            local selector = new("TextButton", {
                Size = UDim2.new(1, 0, 0, controlH()),
                BackgroundColor3 = THEME.field,
                BackgroundTransparency = THEME.fieldT,
                BorderSizePixel = 0,
                AutoButtonColor = true,
                Text = "",
                LayoutOrder = 2,
            }, card)
            addCorner(selector, 12)
            addBorder(selector, THEME.borderT)
            local valueLabel = new("TextLabel", {
                Size = UDim2.new(1, -40, 1, 0),
                Position = UDim2.new(0, 12, 0, 0),
                BackgroundTransparency = 1,
                Font = F_BODY,
                Text = "-",
                TextColor3 = THEME.muted,
                TextSize = bodySize(),
                TextXAlignment = Enum.TextXAlignment.Left,
                TextYAlignment = Enum.TextYAlignment.Center,
                TextTruncate = Enum.TextTruncate.AtEnd,
            }, selector)
            new("TextLabel", {
                Size = UDim2.new(0, 26, 1, 0),
                Position = UDim2.new(1, -26, 0, 0),
                BackgroundTransparency = 1,
                Font = F_MED,
                Text = "▼",
                TextColor3 = THEME.muted,
                TextSize = 10,
                TextXAlignment = Enum.TextXAlignment.Center,
                TextYAlignment = Enum.TextYAlignment.Center,
            }, selector)

            local function refreshPreview()
                if multi then
                    local names = {}
                    for _, name in ipairs(options) do
                        if selectedSet[name] then names[#names + 1] = name end
                    end
                    for name in pairs(selectedSet) do
                        if not optSet[name] then names[#names + 1] = name end
                    end
                    if #names == 0 then
                        valueLabel.Text = noneText()
                        valueLabel.TextColor3 = THEME.muted
                    else
                        if #names <= 2 then
                            valueLabel.Text = table.concat(names, ", ")
                        else
                            valueLabel.Text = names[1] .. ", " .. names[2] .. "  +" .. tostring(#names - 2)
                        end
                        valueLabel.TextColor3 = THEME.text
                    end
                else
                    if selectedValue == "" then
                        valueLabel.Text = noneText()
                        valueLabel.TextColor3 = THEME.muted
                    else
                        valueLabel.Text = selectedValue
                        valueLabel.TextColor3 = THEME.text
                    end
                end
            end
            refreshPreview()

            function obj:ClearOptions()
                options = {}
                optSet = {}
                refreshPreview()
            end
            function obj:InsertOptions(list)
                if type(list) ~= "table" then return end
                for _, v in ipairs(list) do
                    if type(v) == "string" and v ~= "" and not optSet[v] then
                        optSet[v] = true
                        options[#options + 1] = v
                    end
                end
                refreshPreview()
            end
            function obj:UpdateSelection(sel)
                if multi then
                    selectedSet = {}
                    if type(sel) == "table" then
                        for k, v in pairs(sel) do
                            if type(v) == "string" then
                                selectedSet[v] = true
                            elseif v == true and type(k) == "string" then
                                selectedSet[k] = true
                            end
                        end
                    elseif type(sel) == "string" and sel ~= "" then
                        selectedSet[sel] = true
                    end
                else
                    if type(sel) == "string" then
                        selectedValue = sel
                    elseif type(sel) == "table" and type(sel[1]) == "string" then
                        selectedValue = sel[1]
                    else
                        selectedValue = ""
                    end
                end
                refreshPreview()
            end
            function obj:UpdateName(s)
                obj.Settings.Name = tostring(s or "")
                setTitle(obj.Settings.Name)
            end
            obj._options = function()
                return options
            end
            obj._multi = multi
            obj._search = search
            obj._isSelected = function(name)
                if multi then return selectedSet[name] == true end
                return selectedValue == name
            end
            obj._applyOption = function(name)
                if multi then
                    if selectedSet[name] then
                        selectedSet[name] = nil
                    else
                        selectedSet[name] = true
                    end
                    refreshPreview()
                else
                    selectedValue = name
                    refreshPreview()
                end
            end
            obj._commit = function()
                if multi then
                    local out = {}
                    for name, v in pairs(selectedSet) do
                        if v then out[name] = true end
                    end
                    if o and o.Callback then pcall(o.Callback, out) end
                else
                    if o and o.Callback then pcall(o.Callback, selectedValue) end
                end
            end
            obj._snapshot = function()
                if multi then
                    local copy = {}
                    for name, v in pairs(selectedSet) do
                        if v then copy[name] = true end
                    end
                    return copy
                end
                return selectedValue
            end
            obj._restore = function(snap)
                if multi then
                    selectedSet = {}
                    if type(snap) == "table" then
                        for name, v in pairs(snap) do
                            if v then selectedSet[name] = true end
                        end
                    end
                else
                    selectedValue = type(snap) == "string" and snap or ""
                end
                refreshPreview()
            end

            selector.Activated:Connect(function()
                if sec.ctx.openPicker then sec.ctx.openPicker(obj) end
            end)
            obj.Settings.Name = (o and o.Name) or ""
            sec.items[#sec.items + 1] = card
            return obj
        end

        return sec
    end

    ------------------------------------------------------------------
    -- Window
    ------------------------------------------------------------------
    function ForgeUI:Window(Settings)
        Settings = Settings or {}
        local Win = {}
        local unloaded = false
        local visible = true
        local unloadedCbs = {}
        local tabs = {}
        local currentTab = nil
        local narrow = false
        local mobile = false
        local topInset = 0
        local ctx = {}
        local conns = {}

        local function track(c)
            conns[#conns + 1] = c
            return c
        end
        ctx.track = track

        local gui = Instance.new("ScreenGui")
        gui.Name = "ForgeMineSellUI"
        gui.Enabled = not Boot.loading
        Boot.interfaceGui, Boot.window = gui, Win
        function Win:Unload()
            if unloaded then return end
            unloaded = true
            for _, cb in ipairs(unloadedCbs) do pcall(cb) end
            for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
            for _, tab in ipairs(tabs) do
                for _, section in ipairs(tab.sectionList) do
                    for _, item in ipairs(section.items) do pcall(function() item:Destroy() end) end
                end
            end
            pcall(function() gui:Destroy() end)
        end
        gui.ResetOnSpawn = false
        gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
        gui.DisplayOrder = 999999
        gui.IgnoreGuiInset = true
        pcall(function() gui.ScreenInsets = Enum.ScreenInsets.None end)
        local parent = nil
        pcall(function()
            if gethui then parent = gethui() end
        end)
        if not parent then
            pcall(function()
                parent = (cloneref and cloneref(game:GetService("CoreGui"))) or game:GetService("CoreGui")
            end)
        end
        if not parent then parent = LocalPlayer:FindFirstChild("PlayerGui") end
        if parent then
            gui.Parent = parent
        else
            pcall(function() gui.Parent = LocalPlayer:WaitForChild("PlayerGui", 5) end)
        end

        Boot.advance(50)
        local root = new("Frame", {
            Size = UDim2.fromScale(1, 1),
            BackgroundTransparency = 1,
            ClipsDescendants = false,
            ZIndex = 1,
        }, gui)

        local base = new("Frame", {
            Name = "Base",
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.fromOffset(900, 560),
            BackgroundColor3 = THEME.bg,
            BackgroundTransparency = THEME.bgT,
            BorderSizePixel = 0,
            ClipsDescendants = true,
            ZIndex = 1,
        }, root)
        addCorner(base, 14)
        addBorder(base, THEME.borderT)

        local HEADER_H = 64
        local SUB_H = TOUCH and 48 or 44
        local sidebarW = 184
        local header = new("Frame", {
            Size = UDim2.new(1, 0, 0, HEADER_H),
            BackgroundTransparency = 1,
            Active = true,
            ZIndex = 2,
        }, base)
        local logo = new("TextLabel", { Size = UDim2.fromOffset(32, 32), Position = UDim2.new(0, 20, 0.5, 0), AnchorPoint = Vector2.new(0, 0.5), BackgroundColor3 = THEME.accent, BorderSizePixel = 0, Font = F_BOLD, Text = "G", TextSize = 24, TextColor3 = THEME.accentText }, header)
        addCorner(logo, 10)
        local titleLabel = new("TextLabel", {
            Size = UDim2.new(1, -376, 0, 24),
            Position = UDim2.fromOffset(64, 12),
            BackgroundTransparency = 1,
            Font = F_BOLD,
            Text = Settings.Title or "",
            TextColor3 = THEME.text,
            TextSize = 18,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextYAlignment = Enum.TextYAlignment.Center,
            TextTruncate = Enum.TextTruncate.AtEnd,
        }, header)
        local subtitleLabel = new("TextLabel", {
            Size = UDim2.new(1, -376, 0, 18),
            Position = UDim2.fromOffset(64, 36),
            BackgroundTransparency = 1,
            Font = F_BODY,
            Text = Settings.Subtitle or "",
            TextColor3 = THEME.muted,
            TextSize = descSize(),
            TextXAlignment = Enum.TextXAlignment.Left,
            TextYAlignment = Enum.TextYAlignment.Center,
            TextTruncate = Enum.TextTruncate.AtEnd,
            Visible = (Settings.Subtitle or "") ~= "",
        }, header)
        local minBtn = new("ImageButton", {
            Size = UDim2.fromOffset(44, 44),
            Position = UDim2.new(1, -64, 0, 10),
            AnchorPoint = Vector2.new(1, 0),
            BackgroundColor3 = THEME.field,
            BackgroundTransparency = 1,
            Image = "",
            AutoButtonColor = true,
            ZIndex = 3,
        }, header)
        addCorner(minBtn, 8)
        new("ImageLabel", {
            Size = UDim2.fromOffset(20, 20),
            Position = UDim2.fromScale(0.5, 0.5),
            AnchorPoint = Vector2.new(0.5, 0.5),
            BackgroundTransparency = 1,
            Image = "rbxassetid://10734896206",
            ImageColor3 = THEME.muted,
            ZIndex = 4,
        }, minBtn)
        local closeBtn = new("ImageButton", {
            Size = UDim2.fromOffset(44, 44),
            Position = UDim2.new(1, -16, 0, 10),
            AnchorPoint = Vector2.new(1, 0),
            BackgroundColor3 = THEME.field,
            BackgroundTransparency = 1,
            Image = "",
            AutoButtonColor = true,
            ZIndex = 3,
        }, header)
        addCorner(closeBtn, 8)
        new("ImageLabel", {
            Size = UDim2.fromOffset(20, 20),
            Position = UDim2.fromScale(0.5, 0.5),
            AnchorPoint = Vector2.new(0.5, 0.5),
            BackgroundTransparency = 1,
            Image = "rbxassetid://15082305656",
            ImageColor3 = THEME.text,
            ZIndex = 4,
        }, closeBtn)
        new("Frame", {
            Size = UDim2.new(1, 0, 0, 1),
            Position = UDim2.fromOffset(0, HEADER_H - 1),
            BackgroundColor3 = THEME.border,
            BackgroundTransparency = 0.5,
            BorderSizePixel = 0,
        }, header)

        ------------------------------------------------------------
        -- Search box + dropdown ผลลัพธ์
        ------------------------------------------------------------
        local searchFrame = new("Frame", {
            Name = "SearchFrame",
            Position = UDim2.new(1, -116, 0.5, 0),
            AnchorPoint = Vector2.new(1, 0.5),
            Size = UDim2.fromOffset(184, 44),
            BackgroundColor3 = THEME.card,
            BorderSizePixel = 0,
            ZIndex = 4,
        }, header)
        addCorner(searchFrame, 10)
        local searchStroke = addBorder(searchFrame, THEME.borderT, 1, THEME.border)
        new("ImageLabel", {
            Size = UDim2.fromOffset(14, 14),
            Position = UDim2.new(0, 9, 0.5, 0),
            AnchorPoint = Vector2.new(0, 0.5),
            BackgroundTransparency = 1,
            Image = "rbxassetid://97131814650534",
            ImageColor3 = THEME.muted,
            ZIndex = 5,
        }, searchFrame)
        local sOpen = new("TextButton", {
            Size = UDim2.fromScale(1, 1),
            BackgroundTransparency = 1,
            Text = "",
            AutoButtonColor = false,
            ZIndex = 4,
        }, searchFrame)
        local sBox = new("TextBox", {
            Name = "Box",
            Size = UDim2.new(1, -50, 1, 0),
            Position = UDim2.new(0, 28, 0.5, 0),
            AnchorPoint = Vector2.new(0, 0.5),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ClearTextOnFocus = false,
            Font = F_BODY,
            PlaceholderColor3 = THEME.muted,
            PlaceholderText = tr("Search settings...", "ค้นหาการตั้งค่า..."),
            Text = "",
            TextColor3 = THEME.text,
            TextSize = TOUCH and 16 or 13,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextYAlignment = Enum.TextYAlignment.Center,
            ZIndex = 5,
        }, searchFrame)
        local sClear = new("ImageButton", {
            Name = "Clear",
            Size = UDim2.fromOffset(44, 44),
            Position = UDim2.new(1, 0, 0.5, 0),
            AnchorPoint = Vector2.new(1, 0.5),
            BackgroundTransparency = 1,
            Image = "",
            AutoButtonColor = false,
            Visible = false,
            ZIndex = 5,
        }, searchFrame)
        new("ImageLabel", {
            Size = UDim2.fromOffset(14, 14),
            Position = UDim2.fromScale(0.5, 0.5),
            AnchorPoint = Vector2.new(0.5, 0.5),
            BackgroundTransparency = 1,
            Image = "rbxassetid://15082305656",
            ImageColor3 = THEME.muted,
            ZIndex = 6,
        }, sClear)
        local sDrop = new("Frame", {
            Name = "SearchDropdown",
            Position = UDim2.new(1, -16, 0, HEADER_H),
            AnchorPoint = Vector2.new(1, 0),
            Size = UDim2.fromOffset(TOUCH and 220 or 280, 0),
            BackgroundColor3 = THEME.card,
            BorderSizePixel = 0,
            Visible = false,
            ZIndex = 30,
        }, base)
        addCorner(sDrop, 12)
        addBorder(sDrop, THEME.borderT, 1, THEME.border)
        local sList = new("ScrollingFrame", {
            Name = "Scroll",
            Size = UDim2.new(1, -8, 1, -8),
            Position = UDim2.fromOffset(4, 4),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            CanvasSize = UDim2.new(0, 0, 0, 0),
            AutomaticCanvasSize = Enum.AutomaticSize.Y,
            ScrollingDirection = Enum.ScrollingDirection.Y,
            ScrollBarThickness = TOUCH and 5 or 3,
            ScrollBarImageColor3 = THEME.muted,
            ZIndex = 31,
        }, sDrop)
        new("UIListLayout", {
            FillDirection = Enum.FillDirection.Vertical,
            SortOrder = Enum.SortOrder.LayoutOrder,
            Padding = UDim.new(0, 2),
        }, sList)

        local searchIndex = nil
        local function buildSearchIndex()
            if searchIndex then return searchIndex end
            local out = {}
            local cards = ctx.cards or {}
            for _, t in ipairs(tabs) do
                for _, sec in ipairs(t.sectionList) do
                    for _, item in ipairs(sec.items) do
                        local meta = cards[item]
                        if meta then
                            out[#out + 1] = {
                                card = item, tab = t, sub = sec.subTab,
                                getTitle = meta.getTitle, getDesc = meta.getDesc,
                            }
                        end
                    end
                end
            end
            searchIndex = out
            return out
        end

        local function hideSearch()
            sDrop.Visible = false
            sClear.Visible = false
        end

        local function clearSearchRows()
            for _, ch in ipairs(sList:GetChildren()) do
                if ch:IsA("GuiObject") then ch:Destroy() end
            end
        end

        local function jumpToEntry(e)
            sBox.Text = ""
            pcall(function() sBox:ReleaseFocus() end)
            hideSearch()
            local tab = e.tab
            if not tab then return end
            -- กางกลุ่มที่พับอยู่ให้เห็นการ์ด
            for _, sec in ipairs(tab.sectionList) do
                local lastHeader = nil
                for _, item in ipairs(sec.items) do
                    if item.Name == "ForgeGroupHeader" then
                        lastHeader = item
                    elseif item == e.card and lastHeader and tab.collapsed[lastHeader] then
                        tab.collapsed[lastHeader] = nil
                    end
                end
            end
            if e.sub then tab.activeSub = e.sub end
            tab:Select()
            task.spawn(function()
                task.wait(0.06)
                local parent = e.card.Parent
                if parent and parent:IsA("ScrollingFrame") then
                    local relY = e.card.AbsolutePosition.Y - parent.AbsolutePosition.Y + parent.CanvasPosition.Y
                    local maxY = math.max(0, (parent.AbsoluteCanvasSize and parent.AbsoluteCanvasSize.Y or 0) - parent.AbsoluteSize.Y)
                    relY = math.clamp(relY - 14, 0, maxY)
                    local target = Vector2.new(0, relY)
                    pcall(function()
                        TweenService:Create(parent, TweenInfo.new(0.2), { CanvasPosition = target }):Play()
                    end)
                    task.wait(0.25)
                    if parent and parent.Parent then
                        pcall(function() parent.CanvasPosition = target end)
                    end
                end
                if e.card and e.card.Parent then
                    local stroke = e.card:FindFirstChildOfClass("UIStroke")
                    if stroke then
                        local oldColor, oldThick = stroke.Color, stroke.Thickness
                        stroke.Color = THEME.accent
                        stroke.Thickness = 1.8
                        task.delay(1.8, function()
                            pcall(function()
                                stroke.Color = oldColor
                                stroke.Thickness = oldThick
                            end)
                        end)
                    end
                end
            end)
        end

        local function refreshSearch()
            local q = string.lower(tostring(sBox.Text or ""))
            clearSearchRows()
            if q == "" then hideSearch(); return end
            sClear.Visible = true
            local idx = buildSearchIndex()
            local hits = {}
            for _, e in ipairs(idx) do
                local title = tostring(e.getTitle() or "")
                local desc = tostring(e.getDesc() or "")
                if string.find(string.lower(title .. " " .. desc), q, 1, true) then
                    hits[#hits + 1] = { e = e, title = title }
                    if #hits >= 30 then break end
                end
            end
            local dropW = math.min(TOUCH and 264 or 320, base.Size.X.Offset - 32)
            if #hits == 0 then
                new("TextLabel", {
                    Size = UDim2.new(1, 0, 0, 34),
                    BackgroundTransparency = 1,
                    Font = F_BODY,
                    Text = tr("No results", "ไม่พบผลลัพธ์"),
                    TextColor3 = THEME.muted,
                    TextSize = descSize(),
                    TextXAlignment = Enum.TextXAlignment.Center,
                    TextYAlignment = Enum.TextYAlignment.Center,
                    LayoutOrder = 1,
                }, sList)
                sDrop.Size = UDim2.fromOffset(dropW, 42)
                sDrop.Visible = true
                return
            end
            for i, h in ipairs(hits) do
                local row = new("TextButton", {
                    Size = UDim2.new(1, 0, 0, 48),
                    BackgroundColor3 = THEME.card,
                    BackgroundTransparency = 1,
                    BorderSizePixel = 0,
                    AutoButtonColor = true,
                    Text = "",
                    LayoutOrder = i,
                }, sList)
                local path = (h.e.tab.nameKey and Fn.L(h.e.tab.nameKey)) or h.e.tab.name or ""
                if h.e.sub then path = path .. " › " .. h.e.sub end
                new("TextLabel", {
                    Size = UDim2.new(1, -12, 0, 22),
                    Position = UDim2.fromOffset(10, 4),
                    BackgroundTransparency = 1,
                    Font = F_MED,
                    Text = h.title,
                    TextColor3 = THEME.text,
                    TextSize = TOUCH and 16 or 14,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    TextYAlignment = Enum.TextYAlignment.Center,
                    TextTruncate = Enum.TextTruncate.AtEnd,
                }, row)
                new("TextLabel", {
                    Size = UDim2.new(1, -12, 0, 16),
                    Position = UDim2.fromOffset(10, 26),
                    BackgroundTransparency = 1,
                    Font = F_BODY,
                    Text = path,
                    TextColor3 = THEME.muted,
                    TextSize = TOUCH and 13 or 12,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    TextYAlignment = Enum.TextYAlignment.Center,
                    TextTruncate = Enum.TextTruncate.AtEnd,
                }, row)
                row.Activated:Connect(function() jumpToEntry(h.e) end)
            end
            local listH = 2 + #hits * 50
            local viewH = math.min(listH, TOUCH and 200 or 264)
            sDrop.Size = UDim2.fromOffset(dropW, viewH + 8)
            sDrop.Visible = true
        end
        sOpen.Activated:Connect(function()
            pcall(function() sBox:CaptureFocus() end)
        end)
        sBox:GetPropertyChangedSignal("Text"):Connect(refreshSearch)
        sBox.Focused:Connect(function() searchStroke.Color = THEME.accent; searchStroke.Transparency = 0 end)
        sBox.FocusLost:Connect(function() searchStroke.Color = THEME.border; searchStroke.Transparency = THEME.borderT end)
        sClear.Activated:Connect(function()
            sBox.Text = ""
            pcall(function() sBox:ReleaseFocus() end)
        end)
        track(UIS.InputBegan:Connect(function(input, gp)
            if gp then return end
            if sDrop.Visible and input.UserInputType == Enum.UserInputType.MouseButton1 then
                local p = input.Position
                local inside = false
                for _, g in ipairs({ sDrop, searchFrame }) do
                    local a, sz = g.AbsolutePosition, g.AbsoluteSize
                    if p.X >= a.X and p.X <= a.X + sz.X and p.Y >= a.Y and p.Y <= a.Y + sz.Y then inside = true; break end
                end
                if not inside then hideSearch() end
            end
        end))

        local sidebar = new("Frame", {
            Name = "Sidebar",
            Position = UDim2.fromOffset(0, HEADER_H),
            Size = UDim2.new(0, sidebarW, 1, -HEADER_H),
            BackgroundColor3 = THEME.tabBar,
            BorderSizePixel = 0,
        }, base)
        new("Frame", {
            Size = UDim2.new(0, 1, 1, 0),
            Position = UDim2.new(1, -1, 0, 0),
            BackgroundColor3 = THEME.border,
            BackgroundTransparency = 0.5,
            BorderSizePixel = 0,
        }, sidebar)
        local tabBar = new("ScrollingFrame", {
            Name = "SidebarTabs",
            Position = UDim2.fromOffset(8, 12),
            Size = UDim2.new(1, -16, 1, -24),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            CanvasSize = UDim2.new(0, 0, 0, 0),
            AutomaticCanvasSize = Enum.AutomaticSize.Y,
            ScrollingDirection = Enum.ScrollingDirection.Y,
            ScrollBarThickness = 0,
            ZIndex = 2,
        }, sidebar)
        new("UIListLayout", {
            FillDirection = Enum.FillDirection.Vertical,
            SortOrder = Enum.SortOrder.LayoutOrder,
            Padding = UDim.new(0, 4),
            HorizontalAlignment = Enum.HorizontalAlignment.Center,
        }, tabBar)
        local pageTitle = new("TextLabel", {
            Name = "PageTitle",
            Position = UDim2.fromOffset(sidebarW + 20, HEADER_H + 8),
            Size = UDim2.new(1, -(sidebarW + 40), 0, 32),
            BackgroundTransparency = 1,
            Font = F_BOLD,
            Text = "",
            TextColor3 = THEME.text,
            TextSize = TOUCH and 20 or 22,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextYAlignment = Enum.TextYAlignment.Center,
            TextTruncate = Enum.TextTruncate.AtEnd,
        }, base)
        local contentTop = HEADER_H + 48
        local contentHost = new("Frame", {
            Position = UDim2.fromOffset(sidebarW + 16, contentTop),
            Size = UDim2.new(1, -(sidebarW + 32), 1, -(contentTop + 16)),
            BackgroundTransparency = 1,
            ClipsDescendants = false,
        }, base)

        -- Floating hide/show icon (always shown on mobile, shown on PC when hidden)
        local FLOAT_SIZE = TOUCH and 52 or 46
        local floating = new("Frame", {
            Size = UDim2.fromOffset(FLOAT_SIZE, FLOAT_SIZE),
            BackgroundColor3 = THEME.accentBg,
            BackgroundTransparency = THEME.accentT,
            BorderSizePixel = 0,
            Active = true,
            Visible = false,
            ZIndex = 10,
        }, root)
        addCorner(floating, 999)
        addBorder(floating, 0.72, 1, THEME.accent)
        local floatBtn = new("TextButton", {
            Size = UDim2.fromScale(1, 1),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            Text = "",
            AutoButtonColor = false,
            ZIndex = 10,
        }, floating)
        floatBtn.Text = "G"
        floatBtn.Font = F_BOLD
        floatBtn.TextSize = TOUCH and 28 or 24
        floatBtn.TextColor3 = THEME.accentText
        local floatDragging, floatMoved, floatDragStart, floatBasePos = false, false, nil, nil
        local floatDraggedOnce = false
        floatBtn.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                floatDragging = true
                floatMoved = false
                floatDragStart = input.Position
                floatBasePos = floating.Position
                input.Changed:Connect(function()
                    if input.UserInputState == Enum.UserInputState.End and floatDragging then
                        floatDragging = false
                        if floatMoved then
                            task.delay(0.2, function() floatMoved = false end)
                        end
                    end
                end)
            end
        end)
        track(UIS.InputChanged:Connect(function(input)
            if not floatDragging then return end
            if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
                local d = input.Position - floatDragStart
                if math.abs(d.X) + math.abs(d.Y) > 8 then
                    floatMoved = true
                    floatDraggedOnce = true
                end
                local cam = workspace.CurrentCamera
                local vp = (cam and cam.ViewportSize) or Vector2.new(1920, 1080)
                local x = math.clamp(floatBasePos.X.Offset + d.X, 4, math.max(4, vp.X - FLOAT_SIZE - 4))
                local y = math.clamp(floatBasePos.Y.Offset + d.Y, topInset + 4, math.max(topInset + 4, vp.Y - FLOAT_SIZE - 4))
                floating.Position = UDim2.fromOffset(x, y)
            end
        end))
        floatBtn.Activated:Connect(function()
            if floatMoved then return end
            Win:SetState(not visible)
        end)

        -- Modal picker (dropdown)
        local modal = new("Frame", {
            Size = UDim2.fromScale(1, 1),
            BackgroundTransparency = 1,
            Visible = false,
            ZIndex = 20,
        }, root)
        local dim = new("TextButton", {
            Size = UDim2.fromScale(1, 1),
            BackgroundColor3 = Color3.fromRGB(0, 0, 0),
            BackgroundTransparency = 0.45,
            BorderSizePixel = 0,
            Text = "",
            AutoButtonColor = false,
            ZIndex = 20,
        }, modal)
        local panel = new("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.fromOffset(400, 420),
            BackgroundColor3 = THEME.bg,
            BackgroundTransparency = THEME.bgT,
            BorderSizePixel = 0,
            ZIndex = 21,
        }, modal)
        addCorner(panel, 20)
        addBorder(panel, THEME.borderT)
        local mTitle = new("TextLabel", {
            Size = UDim2.new(1, -70, 0, 22),
            Position = UDim2.new(0, 16, 0, 12),
            BackgroundTransparency = 1,
            Font = F_BOLD,
            Text = "",
            TextColor3 = THEME.text,
            TextSize = 16,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextYAlignment = Enum.TextYAlignment.Center,
            TextTruncate = Enum.TextTruncate.AtEnd,
        }, panel)
        local mClose = new("TextButton", {
            Size = UDim2.fromOffset(44, 44),
            Position = UDim2.new(1, -12, 0, 8),
            AnchorPoint = Vector2.new(1, 0),
            BackgroundColor3 = THEME.field,
            BackgroundTransparency = THEME.fieldT,
            BorderSizePixel = 0,
            AutoButtonColor = true,
            Font = F_MED,
            Text = "×",
            TextColor3 = THEME.muted,
            TextSize = 18,
        }, panel)
        addCorner(mClose, 999)

        local searchBox = new("Frame", {
            Position = UDim2.new(0, 12, 0, 60),
            Size = UDim2.new(1, -24, 0, TOUCH and 48 or 44),
            BackgroundColor3 = THEME.field,
            BackgroundTransparency = THEME.fieldT,
            BorderSizePixel = 0,
        }, panel)
        addCorner(searchBox, 12)
        addBorder(searchBox, THEME.borderT)
        addPadding(searchBox, 0, 0, 12, 12)
        local mSearch = new("TextBox", {
            Size = UDim2.new(1, 0, 1, 0),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ClearTextOnFocus = false,
            Font = F_BODY,
            PlaceholderColor3 = THEME.muted,
            PlaceholderText = tr("Search...", "ค้นหา..."),
            Text = "",
            TextColor3 = THEME.text,
            TextSize = bodySize(),
            TextXAlignment = Enum.TextXAlignment.Left,
            TextYAlignment = Enum.TextYAlignment.Center,
        }, searchBox)

        local mList = new("ScrollingFrame", {
            Position = UDim2.new(0, 12, 0, 90),
            Size = UDim2.new(1, -24, 1, -150),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            CanvasSize = UDim2.new(0, 0, 0, 0),
            AutomaticCanvasSize = Enum.AutomaticSize.Y,
            ScrollingDirection = Enum.ScrollingDirection.Y,
            ScrollBarThickness = TOUCH and 7 or 4,
            ScrollBarImageColor3 = THEME.muted,
            ScrollBarImageTransparency = 0.45,
            VerticalScrollBarInset = Enum.ScrollBarInset.ScrollBar,
        }, panel)
        new("UIListLayout", {
            FillDirection = Enum.FillDirection.Vertical,
            SortOrder = Enum.SortOrder.LayoutOrder,
            Padding = UDim.new(0, 6),
            HorizontalAlignment = Enum.HorizontalAlignment.Left,
        }, mList)

        local mDone = new("TextButton", {
            AnchorPoint = Vector2.new(0.5, 1),
            Position = UDim2.new(0.5, 0, 1, -12),
            Size = UDim2.new(1, -24, 0, TOUCH and 48 or 40),
            BackgroundColor3 = THEME.accentBg,
            BackgroundTransparency = THEME.accentT,
            BorderSizePixel = 0,
            AutoButtonColor = true,
            Font = F_MED,
            Text = tr("Done", "ตกลง"),
            TextColor3 = THEME.accentText,
            TextSize = bodySize(),
            Visible = false,
        }, panel)
        addCorner(mDone, 14)

        local pickerDrop = nil
        local pickerFilter = ""
        local pickerBackup = nil

        local pickerRebuild -- forward

        local function pickerClose(cancel)
            local d = pickerDrop
            if cancel and d and d._restore and pickerBackup ~= nil then
                pcall(d._restore, pickerBackup)
            end
            pickerDrop = nil
            pickerBackup = nil
            modal.Visible = false
        end

        pickerRebuild = function()
            local drop = pickerDrop
            if not drop then return end
            for _, ch in ipairs(mList:GetChildren()) do
                if ch:IsA("GuiObject") then ch:Destroy() end
            end
            local opts = drop._options()
            local q = pickerFilter
            local rowH = TOUCH and 56 or 48
            local count = 0
            for _, name in ipairs(opts) do
                local match = (q == "") or (string.find(string.lower(name), q, 1, true) ~= nil)
                if match then
                    count = count + 1
                    local selected = drop._isSelected(name)
                    local row = new("TextButton", {
                        Size = UDim2.new(1, -6, 0, rowH),
                        BackgroundColor3 = selected and THEME.fieldHover or THEME.card,
                        BackgroundTransparency = selected and THEME.accentT or THEME.cardT,
                        BorderSizePixel = 0,
                        AutoButtonColor = true,
                        Text = "",
                        LayoutOrder = count,
                    }, mList)
                    addCorner(row, 12)
                    local box = new("Frame", {
                        Size = UDim2.fromOffset(20, 20),
                        Position = UDim2.new(0, 10, 0.5, 0),
                        AnchorPoint = Vector2.new(0, 0.5),
                        BackgroundColor3 = selected and THEME.accent or THEME.field,
                        BackgroundTransparency = selected and 0 or THEME.fieldT,
                        BorderSizePixel = 0,
                    }, row)
                    addCorner(box, 6)
                    if selected then
                        new("Frame", {
                            Size = UDim2.fromOffset(10, 10),
                            Position = UDim2.new(0.5, 0, 0.5, 0),
                            AnchorPoint = Vector2.new(0.5, 0.5),
                            BackgroundColor3 = Color3.fromRGB(255, 255, 255),
                            BorderSizePixel = 0,
                        }, box)
                    else
                        addBorder(box, 0.3)
                    end
                    new("TextLabel", {
                        Size = UDim2.new(1, -48, 1, 0),
                        Position = UDim2.new(0, 38, 0, 0),
                        BackgroundTransparency = 1,
                        Font = F_BODY,
                        Text = name,
                        TextColor3 = THEME.text,
                        TextSize = bodySize(),
                        TextXAlignment = Enum.TextXAlignment.Left,
                        TextYAlignment = Enum.TextYAlignment.Center,
                        TextTruncate = Enum.TextTruncate.AtEnd,
                    }, row)
                    row.Activated:Connect(function()
                        if not pickerDrop then return end
                        local d = pickerDrop
                        if d._multi then
                            d._applyOption(name)
                            pickerRebuild()
                        else
                            d._applyOption(name)
                            pickerClose(false)
                            d._commit()
                        end
                    end)
                end
            end
            if count == 0 then
                new("TextLabel", {
                    Size = UDim2.new(1, 0, 0, 44),
                    BackgroundTransparency = 1,
                    Font = F_BODY,
                    Text = tr("No options yet", "ยังไม่มีตัวเลือก"),
                    TextColor3 = THEME.muted,
                    TextSize = 13,
                    TextXAlignment = Enum.TextXAlignment.Center,
                    TextYAlignment = Enum.TextYAlignment.Center,
                }, mList)
            end
        end

        mSearch:GetPropertyChangedSignal("Text"):Connect(function()
            pickerFilter = string.lower(mSearch.Text or "")
            if pickerDrop then pickerRebuild() end
        end)
        dim.Activated:Connect(function() pickerClose(true) end)
        mClose.Activated:Connect(function() pickerClose(true) end)
        mDone.Activated:Connect(function()
            local d = pickerDrop
            pickerClose(false)
            if d then d._commit() end
        end)

        function ctx.openPicker(drop)
            if drop._onOpen then pcall(drop._onOpen) end
            local cam = workspace.CurrentCamera
            local vp = (cam and cam.ViewportSize) or Vector2.new(1920, 1080)
            pickerDrop = nil
            pickerBackup = drop._snapshot and drop._snapshot() or nil
            pickerFilter = ""
            mSearch.Text = ""
            pickerDrop = drop
            mTitle.Text = drop.Settings.Name or ""
            local useSearch = drop._search or (#drop._options() > 10)
            searchBox.Visible = useSearch
            mDone.Visible = drop._multi
            local listTop = useSearch and (TOUCH and 116 or 112) or 60
            local listBottom = drop._multi and (TOUCH and 72 or 64) or 12
            mList.Position = UDim2.new(0, 12, 0, listTop)
            mList.Size = UDim2.new(1, -24, 1, -(listTop + listBottom))
            local w = math.min(TOUCH and 520 or 430, math.max(240, vp.X - (TOUCH and 16 or 24)))
            local h = TOUCH and math.min(math.floor(vp.Y * 0.88), vp.Y - topInset - 16) or math.min(540, math.max(220, math.min(math.floor(vp.Y * 0.62), vp.Y - topInset - 24)))
            panel.Size = UDim2.fromOffset(w, h)
            panel.Position = UDim2.fromOffset(math.floor(vp.X / 2), math.floor(topInset + (vp.Y - topInset) / 2))
            modal.Visible = true
            pickerRebuild()
        end

        -- Drag window (PC + mobile), clamped inside screen
        local dragging, dragStart, dragCenter = false, nil, nil
        header.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                dragging = true
                dragStart = input.Position
                dragCenter = Vector2.new(
                    base.AbsolutePosition.X + base.AbsoluteSize.X / 2,
                    base.AbsolutePosition.Y + base.AbsoluteSize.Y / 2
                )
                input.Changed:Connect(function()
                    if input.UserInputState == Enum.UserInputState.End then
                        dragging = false
                    end
                end)
            end
        end)
        track(UIS.InputChanged:Connect(function(input)
            if not dragging then return end
            if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
                local cam = workspace.CurrentCamera
                local vp = (cam and cam.ViewportSize) or Vector2.new(1920, 1080)
                local w, h = base.AbsoluteSize.X, base.AbsoluteSize.Y
                local d = input.Position - dragStart
                local minX, maxX = w / 2, math.max(w / 2, vp.X - w / 2)
                local minY, maxY = topInset + h / 2, math.max(topInset + h / 2, vp.Y - h / 2)
                local cx = math.clamp(dragCenter.X + d.X, minX, maxX)
                local cy = math.clamp(dragCenter.Y + d.Y, minY, maxY)
                base.Position = UDim2.fromOffset(math.floor(cx), math.floor(cy))
            end
        end))

        minBtn.Activated:Connect(function()
            Win:SetState(false)
        end)
        closeBtn.Activated:Connect(function()
            if Win.OnClose then pcall(Win.OnClose) end
        end)
        track(UIS.InputBegan:Connect(function(input, gameProcessed)
            if gameProcessed then return end
            if input.KeyCode == Enum.KeyCode.RightControl then
                Win:SetState(not visible)
            end
        end))

        function Win:UpdateTitle(s)
            titleLabel.Text = tostring(s or "")
            if currentTab then pageTitle.Text = (currentTab.nameKey and Fn.L(currentTab.nameKey)) or currentTab.name end
        end
        function Win:UpdateSubtitle(s)
            subtitleLabel.Text = tostring(s or "")
            subtitleLabel.Visible = subtitleLabel.Text ~= "" and base.Size.X.Offset >= 560
        end
        function Win:SetState(v)
            visible = v and true or false
            base.Visible = visible
            floating.Visible = (not visible) or mobile
            if not visible then
                pickerClose(true)
                sDrop.Visible = false
            end
        end
        function Win:GetState()
            return visible
        end
        function Win:ApplyTheme(name)
            local p = THEME_PRESETS[name]
            if not p then return false end
            local function ckey(c)
                return math.floor(c.R * 255 + 0.5) .. "," .. math.floor(c.G * 255 + 0.5) .. "," .. math.floor(c.B * 255 + 0.5)
            end
            local function rgb(k) return Color3.fromRGB(p[k][1], p[k][2], p[k][3]) end
            -- สีพื้น/ขอบ (BackgroundColor3, UIStroke, ImageColor3)
            local map = {}
            for _, k in ipairs({ "bg", "card", "field", "fieldHover", "border", "accent", "accentBg", "accentText", "tabBar", "tabSel", "divider", "knobOff" }) do
                if THEME[k] and p[k] then map[ckey(THEME[k])] = rgb(k) end
            end
            -- สีตัวหนังสือ (ให้ text/muted ชนะ accent เพราะสีขาวซ้ำกัน)
            local textMap = {}
            if THEME.accent and p.accent then textMap[ckey(THEME.accent)] = rgb("accent") end
            if THEME.text and p.text then textMap[ckey(THEME.text)] = rgb("text") end
            if THEME.muted and p.muted then textMap[ckey(THEME.muted)] = rgb("muted") end
            if THEME.accentText and p.accentText then textMap[ckey(THEME.accentText)] = rgb("accentText") end
            -- สีคงที่ที่ใช้ในคอมโพเนนต์ (พื้นแถบแท็บย่อย)
            local extras = {
                { THEME.tabBar, p.tabBar },
            }
            for _, e in ipairs(extras) do
                local k = ckey(e[1])
                if not map[k] then map[k] = Color3.fromRGB(e[2][1], e[2][2], e[2][3]) end
            end
            for k, v in pairs(p) do
                THEME[k] = Color3.fromRGB(v[1], v[2], v[3])
            end
            for _, d in ipairs(gui:GetDescendants()) do
                if d:IsA("GuiObject") then
                    local nc = map[ckey(d.BackgroundColor3)]
                    if nc then pcall(function() d.BackgroundColor3 = nc end) end
                    if d:IsA("TextLabel") or d:IsA("TextButton") or d:IsA("TextBox") then
                        local nt = textMap[ckey(d.TextColor3)] or map[ckey(d.TextColor3)]
                        if nt then pcall(function() d.TextColor3 = nt end) end
                    end
                    if d:IsA("ImageLabel") or d:IsA("ImageButton") then
                        local ni = map[ckey(d.ImageColor3)] or textMap[ckey(d.ImageColor3)]
                        if ni then pcall(function() d.ImageColor3 = ni end) end
                    end
                elseif d:IsA("UIStroke") then
                    local ns = map[ckey(d.Color)]
                    if ns then pcall(function() d.Color = ns end) end
                end
            end
            return true
        end
        function Win:SetOpacity(v)
            local t = math.clamp(tonumber(v) or 0, 0, 0.8)
            pcall(function() base.BackgroundTransparency = t end)
            pcall(function() sidebar.BackgroundTransparency = t end)
            return t
        end
        function Win:onUnloaded(cb)
            if type(cb) == "function" then unloadedCbs[#unloadedCbs + 1] = cb end
        end
        local function applySizes()
            local cam = workspace.CurrentCamera
            local vp = (cam and cam.ViewportSize) or Vector2.new(1920, 1080)
            if not vp or vp.X <= 0 or vp.Y <= 0 then vp = Vector2.new(1920, 1080) end
            topInset = 0
            pcall(function()
                local ins = GuiService:GetGuiInset()
                if ins and ins.Y then topInset = ins.Y end
            end)
            mobile = TOUCH and (vp.X < 1100 or vp.Y < 700)
            narrow = (vp.X < 800) or mobile
            local maxW = math.max(1, vp.X - 16)
            local maxH = math.max(1, vp.Y - topInset - 16)
            local w = mobile and maxW or math.min(maxW, math.clamp(math.floor(vp.X * 0.48), 680, 960))
            local h = mobile and math.floor(maxH * 0.96) or math.min(maxH, math.clamp(math.floor(vp.Y * 0.52), 480, 680))
            base.AnchorPoint = Vector2.new(0.5, 0.5)
            base.Size = UDim2.fromOffset(w, h)
            base.Position = UDim2.fromOffset(math.floor(vp.X / 2), math.floor(topInset + (vp.Y - topInset) / 2))
            sidebarW = w < 560 and 68 or (narrow and 156 or 184)
            sidebar.Size = UDim2.new(0, sidebarW, 1, -HEADER_H)
            pageTitle.Position = UDim2.fromOffset(sidebarW + 20, HEADER_H + 8)
            pageTitle.Size = UDim2.fromOffset(math.max(1, w - sidebarW - 40), 32)
            contentHost.Position = UDim2.fromOffset(sidebarW + 16, contentTop)
            contentHost.Size = UDim2.fromOffset(math.max(1, w - sidebarW - 32), math.max(1, h - contentTop - 16))
            local searchW = w < 560 and 120 or 184
            searchFrame.Size = UDim2.fromOffset(searchW, 44)
            titleLabel.Size = UDim2.new(1, -(searchW + 196), 0, 24)
            titleLabel.Position = UDim2.fromOffset(64, 12)
            titleLabel.Visible = w >= 560
            subtitleLabel.Size = UDim2.new(1, -(searchW + 196), 0, 18)
            subtitleLabel.Visible = subtitleLabel.Text ~= "" and w >= 560
            floating.Visible = (not visible) or mobile
            if not floatDraggedOnce then
                floating.Position = UDim2.fromOffset(12, math.floor(topInset + math.max(12, vp.Y * 0.38)))
            end
            for _, tab in ipairs(tabs) do
                tab:_layout(narrow)
            end
        end

        function Win:TabGroup()
            local tg = {}
            local function bindGroups(tab, scroll, list)
                for i, f in ipairs(list) do
                    f.LayoutOrder = i
                    f.Parent = scroll
                end
                local cur, groups = nil, {}
                for _, f in ipairs(list) do
                    if f.Name == "ForgeGroupHeader" then
                        cur = { header = f, body = {} }
                        groups[#groups + 1] = cur
                    elseif cur then
                        cur.body[#cur.body + 1] = f
                    end
                end
                for _, g in ipairs(groups) do
                    local h = g.header
                    local ctrl = ctx.groupHeaders and ctx.groupHeaders[h]
                    local function apply()
                        local c = tab.collapsed[h] and true or false
                        for _, it in ipairs(g.body) do
                            it.Visible = not c
                        end
                        if ctrl and ctrl.setCollapsed then ctrl.setCollapsed(c) end
                    end
                    if not h:GetAttribute("ForgeGroupBound") then
                        h:SetAttribute("ForgeGroupBound", true)
                        h.Activated:Connect(function()
                            tab.collapsed[h] = not tab.collapsed[h]
                            apply()
                        end)
                    end
                    apply()
                end
            end
            function tg:Tab(o)
                o = o or {}
                local tab = { name = o.Name or "Tab", nameKey = o.Key, sectionList = {}, collapsed = {}, subRows = {}, subScrolls = {}, activeSub = nil }

                local btn = new("TextButton", {
                    Size = UDim2.new(1, 0, 0, 48),
                    BackgroundColor3 = THEME.tabSel,
                    BackgroundTransparency = 1,
                    BorderSizePixel = 0,
                    AutoButtonColor = false,
                    Text = "",
                    Selectable = true,
                    LayoutOrder = #tabs + 1,
                }, tabBar)
                addCorner(btn, 8)
                local focusStroke = addBorder(btn, 1, 1, THEME.accent)
                local indicator = new("Frame", {
                    Size = UDim2.fromOffset(3, 24),
                    Position = UDim2.new(0, 2, 0.5, 0),
                    AnchorPoint = Vector2.new(0, 0.5),
                    BackgroundColor3 = THEME.accent,
                    BorderSizePixel = 0,
                    Visible = false,
                }, btn)
                addCorner(indicator, 2)
                local icon = nil
                if o.Image then
                    icon = new("ImageLabel", {
                        Size = UDim2.fromOffset(20, 20),
                        Position = UDim2.new(0, 16, 0.5, 0),
                        AnchorPoint = Vector2.new(0, 0.5),
                        BackgroundTransparency = 1,
                        Image = o.Image,
                        ImageColor3 = THEME.muted,
                    }, btn)
                end
                local lbl = new("TextLabel", {
                    Size = UDim2.new(1, -56, 1, 0),
                    Position = UDim2.fromOffset(48, 0),
                    BackgroundTransparency = 1,
                    Font = F_MED,
                    Text = tab.name,
                    TextColor3 = THEME.muted,
                    TextSize = TOUCH and 16 or 14,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    TextYAlignment = Enum.TextYAlignment.Center,
                    TextTruncate = Enum.TextTruncate.AtEnd,
                }, btn)
                tab.button, tab.label, tab.icon = btn, lbl, icon
                tab.indicator, tab.focusStroke = indicator, focusStroke
                btn.Activated:Connect(function() tab:Select() end)
                btn.MouseEnter:Connect(function()
                    if currentTab ~= tab then
                        btn.BackgroundColor3 = THEME.fieldHover
                        btn.BackgroundTransparency = 0.3
                    end
                end)
                btn.MouseLeave:Connect(function()
                    btn.BackgroundColor3 = THEME.tabSel
                    btn.BackgroundTransparency = currentTab == tab and 0 or 1
                end)
                btn.SelectionGained:Connect(function() focusStroke.Transparency = 0 end)
                btn.SelectionLost:Connect(function() focusStroke.Transparency = currentTab == tab and 0.6 or 1 end)

                local view = new("Frame", {
                    Size = UDim2.fromScale(1, 1),
                    BackgroundTransparency = 1,
                    Visible = false,
                    ClipsDescendants = true,
                }, contentHost)
                tab.view = view
                local function newScroll(parent)
                    local sf = new("ScrollingFrame", {
                        BackgroundTransparency = 1,
                        BorderSizePixel = 0,
                        CanvasSize = UDim2.new(0, 0, 0, 0),
                        AutomaticCanvasSize = Enum.AutomaticSize.Y,
                        ScrollingDirection = Enum.ScrollingDirection.Y,
                        ScrollBarThickness = TOUCH and 7 or 4,
                        ScrollBarImageColor3 = THEME.muted,
                        ScrollBarImageTransparency = 0.45,
                        VerticalScrollBarInset = Enum.ScrollBarInset.ScrollBar,
                        Size = UDim2.fromScale(1, 1),
                    }, parent)
                    new("UIListLayout", {
                        FillDirection = Enum.FillDirection.Vertical,
                        SortOrder = Enum.SortOrder.LayoutOrder,
                        Padding = UDim.new(0, 8),
                        HorizontalAlignment = Enum.HorizontalAlignment.Left,
                    }, sf)
                    addPadding(sf, 4, 12, 2, 8)
                    return sf
                end
                tab.singleScroll = newScroll(view)
                tab.singleScroll.Visible = false

                tab.subBar = new("Frame", {
                    Size = UDim2.new(1, 0, 0, SUB_H),
                    Position = UDim2.fromOffset(0, 0),
                    BackgroundTransparency = 1,
                    BorderSizePixel = 0,
                    Visible = false,
                    ZIndex = 1,
                }, view)
                local subList = new("ScrollingFrame", {
                    Size = UDim2.fromScale(1, 1),
                    BackgroundTransparency = 1,
                    BorderSizePixel = 0,
                    CanvasSize = UDim2.new(0, 0, 0, 0),
                    AutomaticCanvasSize = Enum.AutomaticSize.X,
                    ScrollingDirection = Enum.ScrollingDirection.X,
                    ScrollBarThickness = 0,
                }, tab.subBar)
                local subLayout = new("UIListLayout", {
                    FillDirection = Enum.FillDirection.Horizontal,
                    SortOrder = Enum.SortOrder.LayoutOrder,
                    Padding = UDim.new(0, 8),
                    VerticalAlignment = Enum.VerticalAlignment.Center,
                }, subList)

                function tab:_layout(isNarrow)
                    local cw = math.max(1, contentHost.Size.X.Offset)
                    local ch = math.max(1, contentHost.Size.Y.Offset)
                    local compact = sidebarW <= 72
                    tab.label.Size = compact and UDim2.new(1, -4, 0, 20) or UDim2.new(1, -56, 1, 0)
                    tab.label.Position = compact and UDim2.new(0, 2, 1, -21) or UDim2.fromOffset(48, 0)
                    tab.label.TextXAlignment = compact and Enum.TextXAlignment.Center or Enum.TextXAlignment.Left
                    if tab.icon then
                        tab.icon.Position = compact and UDim2.fromScale(0.5, 0.3) or UDim2.new(0, 16, 0.5, 0)
                        tab.icon.AnchorPoint = Vector2.new(compact and 0.5 or 0, 0.5)
                    end
                    subLayout.Padding = UDim.new(0, isNarrow and 4 or 8)
                    local anySub, subs, subSeen = false, {}, {}
                    for _, sec in ipairs(tab.sectionList) do
                        if sec.subTab then
                            anySub = true
                            if not subSeen[sec.subTab] then
                                subSeen[sec.subTab] = true
                                subs[#subs + 1] = sec.subTab
                            end
                        end
                    end
                    if not anySub then
                        tab.subBar.Visible = false
                        for _, sf in pairs(tab.subScrolls) do sf.Visible = false end
                        tab.singleScroll.Visible = true
                        tab.singleScroll.Size = UDim2.fromOffset(cw, ch)
                        tab.singleScroll.Position = UDim2.fromOffset(0, 0)
                        local list = {}
                        for _, sec in ipairs(tab.sectionList) do
                            for _, frame in ipairs(sec.items) do list[#list + 1] = frame end
                        end
                        bindGroups(tab, tab.singleScroll, list)
                        return
                    end
                    tab.singleScroll.Visible = false
                    tab.subBar.Visible = true
                    tab.subBar.Size = UDim2.fromOffset(cw, SUB_H)
                    local scrollTop = SUB_H + 8
                    local scrollHeight = math.max(1, ch - scrollTop)
                    if not tab.activeSub or not subSeen[tab.activeSub] then tab.activeSub = subs[1] end
                    for i, name in ipairs(subs) do
                        local row = tab.subRows[name]
                        if not row then
                            local rf = new("TextButton", {
                                Size = UDim2.fromOffset(0, SUB_H),
                                AutomaticSize = Enum.AutomaticSize.X,
                                BackgroundColor3 = THEME.field,
                                BorderSizePixel = 0,
                                AutoButtonColor = true,
                                Font = F_MED,
                                Text = name,
                                TextColor3 = THEME.muted,
                                TextSize = TOUCH and 16 or 14,
                                LayoutOrder = i,
                            }, subList)
                            addCorner(rf, 8)
                            addPadding(rf, 0, 0, 16, 16)
                            local stroke = addBorder(rf, THEME.borderT, 1, THEME.border)
                            rf.Activated:Connect(function()
                                tab.activeSub = name
                                tab:_layout(narrow)
                            end)
                            row = { frame = rf, stroke = stroke, label = rf }
                            tab.subRows[name] = row
                        end
                        row.frame.LayoutOrder = i
                        local on = (name == tab.activeSub)
                        row.frame.BackgroundColor3 = on and THEME.tabSel or THEME.field
                        row.stroke.Color = on and THEME.accent or THEME.border
                        row.stroke.Transparency = on and 0.35 or THEME.borderT
                        row.label.TextColor3 = on and THEME.text or THEME.muted
                        local sf = tab.subScrolls[name]
                        if not sf then
                            sf = newScroll(tab.view)
                            tab.subScrolls[name] = sf
                        end
                        sf.Size = UDim2.fromOffset(cw, scrollHeight)
                        sf.Position = UDim2.fromOffset(0, scrollTop)
                        sf.Visible = on
                        local list = {}
                        for _, sec in ipairs(tab.sectionList) do
                            if sec.subTab == name then
                                for _, frame in ipairs(sec.items) do list[#list + 1] = frame end
                            end
                        end
                        bindGroups(tab, sf, list)
                    end
                end

                function tab:Select()
                    currentTab = tab
                    pageTitle.Text = (tab.nameKey and Fn.L(tab.nameKey)) or tab.name
                    for _, t in ipairs(tabs) do
                        local sel = (t == tab)
                        t.view.Visible = sel
                        t.button.BackgroundColor3 = THEME.tabSel
                        t.button.BackgroundTransparency = sel and 0 or 1
                        t.indicator.Visible = sel
                        t.focusStroke.Transparency = sel and 0.6 or 1
                        t.label.TextColor3 = sel and THEME.text or THEME.muted
                        if t.icon then t.icon.ImageColor3 = sel and THEME.accent or THEME.muted end
                    end
                    tab:_layout(narrow)
                end

                function tab:Section(so)
                    local sec = newSection(ctx, (so and so.Side) or "Left")
                    sec.subTab = so and so.SubTab or nil
                    tab.sectionList[#tab.sectionList + 1] = sec
                    return sec
                end

                tabs[#tabs + 1] = tab
                tab:_layout(narrow)
                if currentTab == nil then tab:Select() end
                return tab
            end
            return tg
        end

        applySizes()

        local lastVp = Vector2.new(0, 0)
        task.spawn(function()
            while not unloaded do
                local cam = workspace.CurrentCamera
                local vp = cam and cam.ViewportSize
                if vp and (vp.X ~= lastVp.X or vp.Y ~= lastVp.Y) then
                    lastVp = Vector2.new(vp.X, vp.Y)
                    applySizes()
                end
                task.wait(0.25)
            end
        end)

        return Win
    end

    return ForgeUI
end)()

local uiSyncing = true
local unloading = false
statusLabel = uiRefs.statusLabels

function Fn.addLoc(obj, kind, key, bodyKey)
    uiRefs.loc[#uiRefs.loc + 1] = { obj = obj, kind = kind, key = key, bodyKey = bodyKey }
    return obj
end

function Fn.addUnique(list, seen, name)
    if type(name) == "string" and name ~= "" and not seen[name] then
        seen[name] = true
        list[#list + 1] = name
    end
end

function Fn.buildZoneOptions()
    local names, seen = {}, {}
    for _, n in ipairs(Fn.zoneNameList()) do Fn.addUnique(names, seen, n) end
    for n in pairs(selectedAreas) do Fn.addUnique(names, seen, n) end
    table.sort(names)
    return names
end

function Fn.buildMobZoneOptions()
    local names, seen = {}, {}
    for _, n in ipairs(Fn.zoneNameList()) do Fn.addUnique(names, seen, n) end
    for n in pairs(selectedMobAreas) do Fn.addUnique(names, seen, n) end
    table.sort(names)
    return names
end

function Fn.buildMobOptions()
    local groups = Fn.groupMonsters()
    local names, seen = {}, {}
    for name in pairs(groups) do Fn.addUnique(names, seen, name) end
    for _, name in ipairs(WIKI_MOBS) do
        local base = Fn.mobBaseName(name)
        if base ~= "" then Fn.addUnique(names, seen, base) end
    end
    for name in pairs(selectedMobs) do Fn.addUnique(names, seen, name) end
    table.sort(names)
    return names
end

-- หา rarity ของแร่ (เทียบชื่อผ่าน oreNameKey กันพิมพ์เล็ก/ใหญ่หรือช่องว่างไม่ตรง)
function Fn.oreRarityOf(name)
    local r = oreRarity[name]
    if r then return r end
    local k = Fn.oreNameKey(name)
    for on, orr in pairs(oreRarity) do
        if Fn.oreNameKey(on) == k then return orr end
    end
    return nil
end

-- เรียงแร่ตามความแรร์ก่อน (common -> divine) แร่ที่ยังไม่รู้ rarity ไปท้ายสุดตามตัวอักษร
function Fn.sortOresByRarity(names)
    table.sort(names, function(a, b)
        local ra, rb = Fn.rarityRankOf(Fn.oreRarityOf(a)), Fn.rarityRankOf(Fn.oreRarityOf(b))
        if ra ~= rb then return ra < rb end
        return a:lower() < b:lower()
    end)
    return names
end

function Fn.buildOreOptions()
    Fn.collectOres()
    local keyToDisplay, keys = {}, {}
    local function regName(n)
        local d = Fn.cleanOreName(n)
        local k = Fn.oreNameKey(d)
        if k ~= "" and not keyToDisplay[k] then
            keyToDisplay[k] = d
            keys[#keys + 1] = d
        end
    end
    for name in pairs(seenOres) do regName(name) end
    for _, name in ipairs(WIKI_ORES) do regName(name) end
    for name in pairs(selectedOres) do regName(name) end
    Fn.sortOresByRarity(keys)
    return keys
end

function Fn.buildForgeOreOptions()
    local names = Fn.buildOreOptions()
    local seen = {}
    for _, n in ipairs(names) do seen[Fn.oreNameKey(n)] = true end
    pcall(function()
        for _, it in ipairs(stash.read()) do
            if it.name then
                local d = Fn.cleanOreName(it.name)
                local k = Fn.oreNameKey(d)
                if k ~= "" and not seen[k] then
                    seen[k] = true
                    names[#names + 1] = d
                end
            end
        end
    end)
    if Addons.forge and Addons.forge.getSelectedOres then
        local ok, sel = pcall(Addons.forge.getSelectedOres)
        if ok and type(sel) == "table" then
            for _, n in ipairs(sel) do
                local d = Fn.cleanOreName(n)
                local k = Fn.oreNameKey(d)
                if k ~= "" and not seen[k] then
                    seen[k] = true
                    names[#names + 1] = d
                end
            end
        end
    end
    Fn.sortOresByRarity(names)
    return names
end

function Fn.buildSkipOptions()
    Fn.collectRockNames()
    local names, seen = {}, {}
    local function regName(n)
        local d = Fn.cleanOreName(n)
        local k = Fn.rockNameKey(d)
        if k ~= "" and not seen[k] then
            seen[k] = true
            names[#names + 1] = d
        end
    end
    for name in pairs(seenRockNames) do regName(name) end
    local _, islandNum = Fn.currentIsland()
    for _, name in ipairs(WIKI_ROCKS[islandNum] or {}) do regName(name) end
    for name in pairs(selectedSkipRocks) do regName(name) end
    table.sort(names)
    return names
end

function Fn.buildRarityOptions()
    Fn.collectSellItems()
    local names, seen = {}, {}
    for name in pairs(seenSellRarities) do Fn.addUnique(names, seen, name) end
    for name in pairs(selectedSellRarities) do Fn.addUnique(names, seen, name) end
    table.sort(names, function(a, b)
        local ra, rb = Fn.rarityRankOf(a), Fn.rarityRankOf(b)
        if ra ~= rb then return ra < rb end
        return a:lower() < b:lower()
    end)
    return names
end

function Fn.buildRaceOptions()
    -- ลำดับจาก Addons.race.getRaceList (เรียงตาม % โอกาสสูง->ต่ำ = ธรรมดา->แรร์)
    -- เผ่าที่ไม่อยู่ในลิสต์เกม (เผ่าปัจจุบัน/เป้าหมายที่เซฟไว้) ต่อท้ายตามตัวอักษร
    local names, seen = {}, {}
    if Addons.race and Addons.race.getRaceList then
        local ok, list = pcall(Addons.race.getRaceList)
        if ok and type(list) == "table" then
            for _, n in ipairs(list) do Fn.addUnique(names, seen, n) end
        end
    end
    local extra, extraSeen = {}, {}
    if Addons.race and Addons.race.getCurrentRace then
        local ok, cur = pcall(Addons.race.getCurrentRace)
        if ok and type(cur) == "string" and not seen[cur] then Fn.addUnique(extra, extraSeen, cur) end
    end
    for _, n in ipairs(CFG.raceTargets or {}) do
        if not seen[n] then Fn.addUnique(extra, extraSeen, n) end
    end
    table.sort(extra)
    for _, n in ipairs(extra) do Fn.addUnique(names, seen, n) end
    return names
end

function Fn.pickSelected(options, pred)
    local out = {}
    for _, name in ipairs(options) do
        if pred(name) then out[#out + 1] = name end
    end
    return out
end

function Fn.loadoutNoneLabel()
    return Fn.L("loadoutNone")
end

function Fn.loadoutOptions()
    local out = { Fn.loadoutNoneLabel() }
    for n = 1, 6 do out[#out + 1] = string.format(Fn.L("loadoutName"), n) end
    return out
end

function Fn.loadoutOptionFor(n)
    n = tonumber(n) or 0
    if n <= 0 then return Fn.loadoutNoneLabel() end
    return string.format(Fn.L("loadoutName"), math.clamp(math.floor(n), 1, 6))
end

function Fn.loadoutFromOption(value)
    if value == Fn.loadoutNoneLabel() then return 0 end
    return tonumber(tostring(value):match("(%d+)")) or 0
end

function Fn.modeOptions()
    return { Fn.L("valMine"), Fn.L("valMob") }
end

function Fn.syncDropdownOptions(drop, options)
    local cache = uiRefs.optionCache[drop]
    local same = cache ~= nil and #cache == #options
    if same then
        for i = 1, #options do
            if cache[i] ~= options[i] then same = false; break end
        end
    end
    if not same then
        drop:ClearOptions()
        drop:InsertOptions(options)
        uiRefs.optionCache[drop] = options
    end
end

function Fn.switchMode(newMode)
    if CFG.mode == newMode then return end
    if CFG.mining then Fn.stopMining() end
    CFG.mode = newMode
    setStatus(Fn.L("idle"))
    if refreshUI then refreshUI() else saveConfig() end
end

function Fn.makeMulti(section, nameKey, kind)
    local drop = section:Dropdown({
        Name = Fn.L(nameKey),
        Search = true,
        Multi = true,
        Required = false,
        Options = {},
        Callback = function(sel)
            if uiSyncing then return end
            if type(sel) ~= "table" then sel = {} end
            if kind == "zone" then
                local news = {}
                for name in pairs(sel) do news[name] = true end
                selectedAreas = news
                lastScan = 0
            elseif kind == "mob" then
                local news = {}
                for name in pairs(sel) do news[name] = true end
                selectedMobs = news
            elseif kind == "mobzone" then
                local news = {}
                for name in pairs(sel) do news[name] = true end
                selectedMobAreas = news
                mobZonePtsAt = -math.huge
            elseif kind == "ore" then
                local news = {}
                for name in pairs(sel) do news[name] = true end
                selectedOres = news
                Fn.clearRockSkips()
                lastScan = 0
            elseif kind == "skip" then
                local news = {}
                for name in pairs(sel) do news[name] = true end
                selectedSkipRocks = news
                Fn.clearRockSkips()
                lastScan = 0
            elseif kind == "rarity" then
                local news = {}
                for name in pairs(sel) do news[name] = true end
                selectedSellRarities = news
            elseif kind == "forgeOre" then
                local news = {}
                for name in pairs(sel) do news[name] = true end
                if Addons.forge and Addons.forge.setSelectedOres then
                    pcall(Addons.forge.setSelectedOres, news)
                end
            elseif kind == "boss" then
                -- เลือกบอสหลายตัวได้ ส่งชื่อจริงเรียงตามลำดับที่แสดง (เกาะ 2 -> 3 -> 4)
                local names = {}
                if sel[Fn.L("bossTargetSkeleton")] then names[#names + 1] = "Skeleton King" end
                if sel[Fn.L("bossTargetGolem")] then names[#names + 1] = "Golem" end
                if sel[Fn.L("bossTargetAsura")] then names[#names + 1] = "Asura's Incarnate" end
                if Addons.boss and Addons.boss.setBossList then
                    local okSet, changed = pcall(Addons.boss.setBossList, names)
                    if not okSet or changed == false then refreshUI(); return end
                end
            end
            refreshUI()
        end,
    })
    Fn.addLoc(drop, "Dropdown", nameKey)
    drop._onOpen = function()
        if refreshUI then refreshUI() end
    end
    return drop
end

function Fn.makeSingle(section, nameKey, callback)
    local drop = section:Dropdown({
        Name = Fn.L(nameKey),
        Search = false,
        Multi = false,
        Required = true,
        Options = {},
        Callback = function(value)
            if uiSyncing then return end
            callback(value)
        end,
    })
    Fn.addLoc(drop, "Dropdown", nameKey)
    return drop
end

function Fn.makeToggle(section, nameKey, defaultState, callback)
    local t = section:Toggle({
        Name = Fn.L(nameKey),
        Default = defaultState and true or false,
        Callback = function(value)
            if uiSyncing then return end
            callback(value and true or false)
        end,
    })
    Fn.addLoc(t, "Toggle", nameKey)
    return t
end

function Fn.makeNumberInput(section, nameKey, defaultText, minv, maxv, callback, allowNeg)
    local inp
    inp = section:Input({
        Name = Fn.L(nameKey),
        Placeholder = "0",
        AcceptedCharacters = function(v)
            -- เก็บตัวเลขล้วน และถ้าให้ค่าลบได้ให้มี '-' ได้แค่ตัวเดียวหน้าเลข (เดิมพิมพ์ "12-3" ได้)
            local raw = tostring(v)
            local digits = raw:gsub("%D", "")
            if allowNeg and raw:sub(1, 1) == "-" then return "-" .. digits end
            return digits
        end,
        Default = tostring(defaultText),
        Callback = function(text)
            if uiSyncing then return end
            local n = tonumber(text)
            if allowNeg and n == nil then return end -- พิมพ์ '-' หรือ '-' ยังไม่ครบ อย่าเพิ่ง clamp
            local v = math.clamp(math.floor(n or minv), minv, maxv)
            callback(v)
            local fixed = tostring(v)
            if text ~= fixed and inp then
                inp:UpdateText(fixed, true)
            end
            saveConfig()
        end,
    })
    Fn.addLoc(inp, "Input", nameKey)
    return inp
end

function Fn.addDesc(section, key, bodyKey)
    local p = section:Paragraph({ Header = Fn.L(key), Body = Fn.L(bodyKey) })
    Fn.addLoc(p, "Paragraph", key, bodyKey)
    return p
end

local win
win = ForgeUI:Window({
    Title = Fn.L("title"),
    Subtitle = Fn.L("tabRockDesc"),
    Size = UDim2.fromOffset(880, 640),
    DragStyle = 1,
    DisabledWindowControls = {},
    ShowUserInfo = false,
    Keybind = Enum.KeyCode.RightControl,
    AcrylicBlur = true,
})
Boot.advance(55)
mainFrame = {
    Unload = function()
        if unloading then return end
        unloading = true
        pcall(function() win:Unload() end)
    end,
    SetState = function(_, state)
        pcall(function() win:SetState(state) end)
    end,
    GetState = function()
        local ok, st = pcall(function() return win:GetState() end)
        return ok and st or true
    end,
}
win:onUnloaded(function()
    if unloading then return end
    unloading = true
    if Addons.ms then pcall(Addons.ms.stop) end
end)
-- ปุ่ม X ปิดสคริปต์ทั้งหมด (หยุดขุด/แอดออน + ลบ UI)
function Fn.closeScript()
    if unloading then return end
    unloading = true
    if Addons and Addons.ms and Addons.ms.stop then pcall(Addons.ms.stop) end
    pcall(function() win:Unload() end)
end
win.OnClose = Fn.closeScript

local tabGroup = win:TabGroup()
local mainTabs = {}
local tabHome = tabGroup:Tab({ Name = Fn.L("tabHome"), Key = "tabHome", Image = "rbxassetid://133344323912973" }); mainTabs[#mainTabs + 1] = tabHome
local tabMining = tabGroup:Tab({ Name = Fn.L("tabMining"), Key = "tabMining", Image = "rbxassetid://83367138989408" }); mainTabs[#mainTabs + 1] = tabMining
local tabForge = tabGroup:Tab({ Name = Fn.L("tabForge"), Key = "tabForge", Image = "rbxassetid://83367138989408" }); mainTabs[#mainTabs + 1] = tabForge
local tabMonster = tabGroup:Tab({ Name = Fn.L("tabMonster"), Key = "tabMonster", Image = "rbxassetid://96078708260290" }); mainTabs[#mainTabs + 1] = tabMonster
local tabRaid = tabGroup:Tab({ Name = Fn.L("tabRaid"), Key = "tabRaid", Image = "rbxassetid://96078708260290" }); mainTabs[#mainTabs + 1] = tabRaid
local tabEvent = tabGroup:Tab({ Name = Fn.L("tabEvent"), Key = "tabEvent", Image = "rbxassetid://133344323912973" }); mainTabs[#mainTabs + 1] = tabEvent
uiRefs.tabFrostbound = tabEvent
do
    local tabGuild = tabGroup:Tab({ Name = Fn.L("tabGuild"), Key = "tabGuild", Image = "rbxassetid://133344323912973" })
    mainTabs[#mainTabs + 1] = tabGuild
    local guildL = tabGuild:Section({ Side = "Left" })
    local guildDesc = guildL:Label({ Text = Fn.L("cardGuildTravelDesc") })
    Fn.addLoc(guildDesc, "Label", "cardGuildTravelDesc")
    local guildStatus = guildL:Label({ Text = Fn.L("guildTravelIdle") })
    local guildStatusLoc = { obj = guildStatus, kind = "Label", key = "guildTravelIdle" }
    uiRefs.loc[#uiRefs.loc + 1] = guildStatusLoc
    local guildTravelBusy = false
    local function setGuildStatus(key)
        guildStatusLoc.key = key
        guildStatus:UpdateName(Fn.L(key))
    end
    local guildTravelBtn = guildL:Button({
        Name = Fn.L("cardGuildTravel"),
        Primary = true,
        Callback = function()
            if guildTravelBusy or not alive or unloading then return end
            local remote = Fn.getRemote("GuildService", "TravelToIsland")
            if not remote then
                setGuildStatus("guildTravelMissing")
                return
            end
            guildTravelBusy = true
            setGuildStatus("guildTravelRequesting")
            local ok, res = invokeWithTimeout(remote, CFG.guildTravelTimeout)
            guildTravelBusy = false
            if not alive or unloading then return end
            local reply = type(res) == "table" and (res.Ok ~= nil and res or res[1])
            if ok and type(reply) == "table" and reply.Ok == true then
                setGuildStatus("guildTraveling")
            else
                setGuildStatus("guildTravelFailed")
            end
        end,
    })
    Fn.addLoc(guildTravelBtn, "Button", "cardGuildTravel")
    local guildLeaveBtn = guildL:Button({
        Name = Fn.L("cardGuildLeave"),
        Callback = function()
            if guildTravelBusy or not alive or unloading then return end
            local remote = Fn.getRemote("GuildService", "LeaveIsland")
            if not remote then
                setGuildStatus("guildLeaveMissing")
                return
            end
            guildTravelBusy = true
            setGuildStatus("guildLeaveRequesting")
            local ok, res = invokeWithTimeout(remote, CFG.guildTravelTimeout)
            guildTravelBusy = false
            if not alive or unloading then return end
            local reply = type(res) == "table" and (res.Ok ~= nil and res or res[1])
            if ok and type(reply) == "table" and reply.Ok == true then
                setGuildStatus("guildLeaving")
            else
                setGuildStatus("guildLeaveFailed")
            end
        end,
    })
    Fn.addLoc(guildLeaveBtn, "Button", "cardGuildLeave")

    local bossL = tabGuild:Section({ Side = "Right" })
    local bossHeader = bossL:Header({ Name = Fn.L("guildBossTitle") })
    Fn.addLoc(bossHeader, "Header", "guildBossTitle")
    local bossDesc = bossL:Label({ Text = Fn.L("guildBossDesc") })
    Fn.addLoc(bossDesc, "Label", "guildBossDesc")
    local bossLabel = bossL:Label({ Text = Fn.L("guildBossIdle") })
    local bossState, bossStatusKey, bossBusy = nil, "guildBossIdle", false
    local function renderGuildBoss()
        if not alive or unloading then return end
        if bossStatusKey then
            bossLabel:UpdateName(Fn.L(bossStatusKey))
            return
        end
        local function value(v)
            return v ~= nil and tostring(v) or Fn.L("guildBossUnknown")
        end
        local function flag(v)
            if v == true then return Fn.L("guildBossYes") end
            if v == false then return Fn.L("guildBossNo") end
            return Fn.L("guildBossUnknown")
        end
        local function remaining(endsAt)
            if type(endsAt) ~= "number" or endsAt <= 0 or type(bossState.Now) ~= "number" then
                return Fn.L("guildBossUnknown")
            end
            return Fn.L("guildBossSeconds"):format(math.ceil(math.max(0, endsAt - bossState.Now)))
        end
        local ores = type(bossState.RandomOres) == "table" and bossState.RandomOres or {}
        local lines = { Fn.L("guildBossSummary"):format(
            value(bossState.State), value(bossState.TierName or bossState.Tier),
            value(bossState.Health), value(bossState.MembersHere),
            value(bossState.GuildLevel), value(bossState.GuildXP),
            flag(bossState.CanSummon), flag(bossState.Defeated), flag(bossState.ChestClaimed),
            remaining(bossState.CountdownEndsAt), remaining(bossState.ResetsAt), remaining(bossState.RetryAt),
            value(bossState.PartyHealth), value(ores.Count), value(ores.Amount)
        ) }
        for _, group in ipairs({
            { key = "guildBossRewards", entries = bossState.Rewards },
            { key = "guildBossBonus", entries = bossState.Bonus, bonus = true },
        }) do
            lines[#lines + 1] = Fn.L(group.key)
            local entries = type(group.entries) == "table" and group.entries or {}
            if #entries == 0 then lines[#lines + 1] = Fn.L("guildBossUnknown") end
            for _, item in ipairs(entries) do
                if type(item) == "table" and type(item.Key) == "string" then
                    local text = Fn.L("guildBossRewardLine"):format(item.Key, value(item.Amount))
                    if group.bonus then text = text .. Fn.L("guildBossChance"):format(value(item.Chance)) end
                    lines[#lines + 1] = text
                end
            end
        end
        bossLabel:UpdateName(table.concat(lines, "\n"))
    end
    uiRefs.guildBossRender = renderGuildBoss
    local bossRefreshBtn = bossL:Button({
        Name = Fn.L("guildBossRefresh"),
        Callback = function()
            if bossBusy or not alive or unloading then return end
            bossState = nil
            local remote = Fn.getRemote("GuildService", "GetBossState")
            if not remote then
                bossStatusKey = "guildBossMissing"
                renderGuildBoss()
                return
            end
            bossBusy = true
            bossStatusKey = "guildBossLoading"
            renderGuildBoss()
            local ok, res = invokeWithTimeout(remote, CFG.guildBossTimeout)
            bossBusy = false
            if not alive or unloading then return end
            local state = type(res) == "table" and (res.State ~= nil and res or res[1])
            if ok and type(state) == "table" and type(state.State) == "string" then
                bossState, bossStatusKey = state, nil
            else
                bossStatusKey = "guildBossFailed"
            end
            renderGuildBoss()
        end,
    })
    Fn.addLoc(bossRefreshBtn, "Button", "guildBossRefresh")
end
local tabDungeon = tabRaid -- Raid + Dungeon รวมเป็นแท็บเดียว (แยกด้วย SubTab)
local tabSell = tabGroup:Tab({ Name = Fn.L("tabSelling"), Key = "tabSelling", Image = "rbxassetid://90615959421366" }); mainTabs[#mainTabs + 1] = tabSell
local tabSetting = tabGroup:Tab({ Name = Fn.L("tabSetting"), Key = "tabSetting", Image = "rbxassetid://90615959421366" }); mainTabs[#mainTabs + 1] = tabSetting
local tabMisc = tabGroup:Tab({ Name = Fn.L("tabMisc"), Key = "tabMisc", Image = "rbxassetid://96078708260290" }); mainTabs[#mainTabs + 1] = tabMisc
do
    local waypointL = tabMisc:Section({ Side = "Left", SubTab = Fn.L("tabTeleport") })
    local waypointHeader = waypointL:Header({ Name = Fn.L("waypointTitle") })
    Fn.addLoc(waypointHeader, "Header", "waypointTitle")
    local waypointDesc = waypointL:Label({ Text = Fn.L("waypointDesc") })
    Fn.addLoc(waypointDesc, "Label", "waypointDesc")
    local waypointStatus = waypointL:Label({ Text = Fn.L("waypointIdle") })
    local waypointStatusLoc = { obj = waypointStatus, kind = "Label", key = "waypointIdle" }
    uiRefs.loc[#uiRefs.loc + 1] = waypointStatusLoc
    local waypointBusy = false
    local function setWaypointStatus(key)
        waypointStatusLoc.key = key
        waypointStatus:UpdateName(Fn.L(key))
    end
    local function teleportWaypoint(destination)
        if waypointBusy or not alive or unloading then return end
        local remote = Fn.getRemote("WaypointService", "RequestTeleport")
        if not remote then
            setWaypointStatus("waypointMissing")
            return
        end
        waypointBusy = true
        if CFG.mining then Fn.stopMining() else Fn.releaseHover() end
        setWaypointStatus("waypointRequesting")
        local ok, res = invokeWithTimeout(remote, CFG.waypointTimeout, destination)
        waypointBusy = false
        if not alive or unloading then return end
        local accepted = res == true or (type(res) == "table" and res[1] == true)
        setWaypointStatus(ok and accepted and "waypointAccepted" or "waypointFailed")
    end
    local asuraBtn = waypointL:Button({
        Name = Fn.L("waypointAsura"),
        Callback = function() teleportWaypoint("Asura's Temple") end,
    })
    Fn.addLoc(asuraBtn, "Button", "waypointAsura")
    local townHallBtn = waypointL:Button({
        Name = Fn.L("waypointTownHall"),
        Callback = function() teleportWaypoint("Town Hall") end,
    })
    Fn.addLoc(townHallBtn, "Button", "waypointTownHall")
    -- waypoint อื่นที่ยืนยันจากไฟล์ dump แผนที่ (Workspace.Waypoints ตรงกับแผง Waypoint ของเกม)
    local WAYPOINT_BUTTONS = {
        { dest = "Village", key = "waypointVillage" },
        { dest = "RuinedCave", key = "waypointRuinedCave" },
        { dest = "Goblin King", key = "waypointGoblinKing" },
        { dest = "Ferry", key = "waypointFerry" },
        { dest = "Spider Cave", key = "waypointSpiderCave" },
        { dest = "The Peak", key = "waypointThePeak" },
        { dest = "Holy Tree", key = "waypointHolyTree" },
        { dest = "Bamboo Cave", key = "waypointBambooCave" },
        { dest = "Shogun's Island", key = "waypointShogunIsland" },
        { dest = "Raids", key = "waypointRaids" },
    }
    for _, w in ipairs(WAYPOINT_BUTTONS) do
        local btn = waypointL:Button({
            Name = Fn.L(w.key),
            Callback = function() teleportWaypoint(w.dest) end,
        })
        Fn.addLoc(btn, "Button", w.key)
    end

    -- ย้ายเกาะ 1-4 (วางประตูวาร์ปก่อนแล้วค่อยย้าย)
    local islandHeader = waypointL:Header({ Name = Fn.L("islandTitle") })
    Fn.addLoc(islandHeader, "Header", "islandTitle")
    local islandDesc = waypointL:Label({ Text = Fn.L("islandDesc") })
    Fn.addLoc(islandDesc, "Label", "islandDesc")
    local islandLoaderDesc = waypointL:Label({ Text = Fn.L("islandLoaderDesc") })
    Fn.addLoc(islandLoaderDesc, "Label", "islandLoaderDesc")
    local islandLoader = waypointL:Input({
        Name = Fn.L("islandLoaderName"),
        Placeholder = "https://...",
        Default = CFG.loaderUrl or "",
        Callback = function(text)
            if uiSyncing then return end
            CFG.loaderUrl = (tostring(text or ""):gsub("^%s+", ""):gsub("%s+$", "")):sub(1, 500)
            saveConfig()
        end,
    })
    Fn.addLoc(islandLoader, "Input", "islandLoaderName")
    uiRefs.islandLoader = islandLoader
    local islandStatus = waypointL:Label({ Text = Fn.L("islandIdle") })
    local islandStatusLoc = { obj = islandStatus, kind = "Label", key = "islandIdle" }
    uiRefs.loc[#uiRefs.loc + 1] = islandStatusLoc
    local islandBusy = false
    local function setIslandStatus(key)
        islandStatusLoc.key = key
        islandStatus:UpdateName(Fn.L(key))
    end
    local function teleportIsland(num)
        if islandBusy or not alive or unloading then return end
        islandBusy = true
        if CFG.mining then Fn.stopMining() else Fn.releaseHover() end
        setIslandStatus("islandRequesting")
        local ok, reasonKey = Addons.travelToIsland(num, { requireQueue = false })
        islandBusy = false
        if not alive or unloading then return end
        setIslandStatus(reasonKey or (ok and "islandAccepted" or "islandFailed"))
    end
    for _, def in ipairs(Addons.ISLANDS) do
        local btn = waypointL:Button({
            Name = Fn.L(def.labelKey),
            Callback = function() teleportIsland(def.num) end,
        })
        Fn.addLoc(btn, "Button", def.labelKey)
    end
end
Boot.advance(60)

-- Right side: mode, start/stop, status, language
function Fn.buildRightSection(section)
    local btn = section:Button({
        Name = Fn.L("start"),
        Primary = true,
        Callback = function()
            if CFG.mining then Fn.stopMining() else Fn.startMining() end
        end,
    })
    uiRefs.startButtons[#uiRefs.startButtons + 1] = btn
    local lab = section:Label({ Text = Fn.L("idle") })
    uiRefs.statusLabels[#uiRefs.statusLabels + 1] = lab
    statusLabel = uiRefs.statusLabels
    section:Divider()
    local langDrop = Fn.makeSingle(section, "cardLang", function(value)
        CFG.lang = (value == "English") and "EN" or "TH"
        refreshUI()
    end)
    uiRefs.langDrops[#uiRefs.langDrops + 1] = langDrop
end

-- Farm Rock tab
local rockL = tabMining:Section({ Side = "Left", SubTab = "Auto Mine" })
local sellL = tabSell:Section({ Side = "Left", SubTab = "Auto Sell" })
local combatL = tabMonster:Section({ Side = "Left", SubTab = "Auto Farm" })
local miscL = tabMisc:Section({ Side = "Left", SubTab = "Claims" })
local gearL = tabForge:Section({ Side = "Left", SubTab = "Forge" })
local homeTop = tabHome:Section({ Side = "Left" }) -- Start / status / ภาษา (แสดงก่อน homeL)
local homeL = tabHome:Section({ Side = "Left" }) -- mode + คำอธิบาย
local rockHeader = rockL:Header({ Name = Fn.L("tabMining") })
Fn.addLoc(rockHeader, "Header", "tabMining")

Fn.addDesc(rockL, "cardZone", "cardZoneDesc")
local zoneDrop = Fn.makeMulti(rockL, "cardZone", "zone")

Fn.addDesc(rockL, "cardOre", "cardOreDesc")
local oreDrop = Fn.makeMulti(rockL, "cardOre", "ore")

Fn.addDesc(rockL, "cardSkip", "cardSkipDesc")
local skipDrop = Fn.makeMulti(rockL, "cardSkip", "skip")

Fn.addDesc(rockL, "cardMineLoadout", "cardMineLoadoutDesc")
local mineLoadoutDrop = Fn.makeSingle(rockL, "cardMineLoadout", function(value)
    CFG.mineLoadout = math.clamp(math.floor(Fn.loadoutFromOption(value)), 0, 6)
    saveConfig()
end)
uiRefs.mineLoadoutDrops[#uiRefs.mineLoadoutDrops + 1] = mineLoadoutDrop

-- Auto Comet (ย้ายจาก Monster > Parry & Comet มาไว้หน้า Mine)
Fn.addDesc(rockL, "cardComet", "cardCometDesc")
local cometToggle = Fn.makeToggle(rockL, "cardComet", CFG.autoComet, function(value)
    CFG.autoComet = value
    if Addons.comet and Addons.comet.setEnabled then pcall(Addons.comet.setEnabled, CFG.autoComet) end
    saveConfig()
end)
uiRefs.autoComet = cometToggle

Fn.addDesc(rockL, "cardCometDelay", "cardCometDelayDesc")
local cometDelayInput = Fn.makeNumberInput(rockL, "cardCometDelay", CFG.cometDelayMs, 80, 2000, function(v)
    CFG.cometDelayMs = v
    if Addons.comet and Addons.comet.setHitDelay then pcall(Addons.comet.setHitDelay, CFG.cometDelayMs) end
end)
uiRefs.cometDelayMs = cometDelayInput

Fn.addDesc(sellL, "cardSell", "cardSellDesc")
local sellToggle = Fn.makeToggle(sellL, "cardSell", CFG.autoSell, function(value)
    CFG.autoSell = value
    saveConfig()
    if value then
        lastSellOres = 0
        print(("[ForgeMS][AutoSell] ON (timer=%ds)"):format(CFG.sellInterval))
    else
        print("[ForgeMS][AutoSell] OFF")
    end
end)
uiRefs.autoSell = sellToggle

local sellHeader = sellL:Header({ Name = Fn.L("tabSelling") })
Fn.addLoc(sellHeader, "Header", "tabSelling")
local sellNowBtn = sellL:Button({
    Name = Fn.L("sellNowBtn"),
    Callback = function()
        task.spawn(function()
            print("[ForgeMS][SellManual] manual sell triggered")
            Fn.trySellOres(true)
        end)
    end,
})
Fn.addLoc(sellNowBtn, "Button", "sellNowBtn")

sellL = tabSell:Section({ Side = "Left", SubTab = "Filters" })
local sellFilterHdr = sellL:Header({ Name = Fn.L("hdrFilters") })
Fn.addLoc(sellFilterHdr, "Header", "hdrFilters")
Fn.addDesc(sellL, "cardSellEssence", "cardSellEssenceDesc")
local essenceToggle = Fn.makeToggle(sellL, "cardSellEssence", CFG.sellEssence, function(value)
    CFG.sellEssence = value
    saveConfig()
end)
uiRefs.sellEssence = essenceToggle

Fn.addDesc(sellL, "cardSellRune", "cardSellRuneDesc")
local runeToggle = Fn.makeToggle(sellL, "cardSellRune", CFG.sellRune, function(value)
    CFG.sellRune = value
    saveConfig()
end)
uiRefs.sellRune = runeToggle

Fn.addDesc(sellL, "cardSellQuest", "cardSellQuestDesc")
local questToggle = Fn.makeToggle(sellL, "cardSellQuest", CFG.sellQuest, function(value)
    CFG.sellQuest = value
    saveConfig()
end)
uiRefs.sellQuest = questToggle

Fn.addDesc(sellL, "cardSellConsumables", "cardSellConsumablesDesc")
local consumablesToggle = Fn.makeToggle(sellL, "cardSellConsumables", CFG.sellConsumables, function(value)
    CFG.sellConsumables = value
    saveConfig()
end)
uiRefs.sellConsumables = consumablesToggle

Fn.addDesc(sellL, "cardRarity", "cardRarityDesc")
local rarityDrop = Fn.makeMulti(sellL, "cardRarity", "rarity")

Fn.addDesc(sellL, "cardKeep", "cardKeepDesc")
local keepInput = Fn.makeNumberInput(sellL, "cardKeep", CFG.keepOre, 0, 999999, function(v)
    CFG.keepOre = v
end)
uiRefs.keepOre = keepInput

-- Sell: Auto Potion (ย้ายมาจาก Monster > Boss & Potion)
local potionL = tabSell:Section({ Side = "Left", SubTab = "Potion" })
local hdrPotion = potionL:Header({ Name = Fn.L("grpPotion") })
Fn.addLoc(hdrPotion, "Header", "grpPotion")

Fn.addDesc(potionL, "cardPotion", "cardPotionDesc")
local potionToggle = Fn.makeToggle(potionL, "cardPotion", CFG.autoPotion, function(value)
    CFG.autoPotion = value
    if Addons.potion and Addons.potion.setEnabled then pcall(Addons.potion.setEnabled, CFG.autoPotion) end
    saveConfig()
end)
uiRefs.autoPotion = potionToggle

Fn.addDesc(potionL, "cardPotionInterval", "cardPotionIntervalDesc")
local potionIntervalInput = Fn.makeNumberInput(potionL, "cardPotionInterval", CFG.potionIntervalMin, 1, 5, function(v)
    CFG.potionIntervalMin = v
    if Addons.potion and Addons.potion.setInterval then pcall(Addons.potion.setInterval, CFG.potionIntervalMin) end
end)
uiRefs.potionIntervalMin = potionIntervalInput

Fn.addDesc(potionL, "cardPotionBuy", "cardPotionBuyDesc")
local potionBuyInput = Fn.makeNumberInput(potionL, "cardPotionBuy", CFG.potionBuyCount, 1, 10, function(v)
    CFG.potionBuyCount = v
    if Addons.potion and Addons.potion.setBuyCount then pcall(Addons.potion.setBuyCount, CFG.potionBuyCount) end
end)
uiRefs.potionBuyCount = potionBuyInput

sellL = tabSell:Section({ Side = "Left", SubTab = "Auto Sell" })
local sellTimerHdr = sellL:Header({ Name = Fn.L("hdrSellTimer") })
Fn.addLoc(sellTimerHdr, "Header", "hdrSellTimer")
Fn.addDesc(sellL, "cardSellTimer", "cardSellTimerDesc")
local sellTimerSlider = sellL:Slider({
    Name = Fn.L("cardSellTimer"),
    Default = math.clamp(math.floor(tonumber(CFG.sellInterval) or 60), 1, 180),
    Minimum = 1,
    Maximum = 180,
    DisplayMethod = "Value",
    Precision = 0,
    Callback = function(value)
        if uiSyncing then return end
        CFG.sellInterval = math.clamp(math.floor(tonumber(value) or CFG.sellInterval), 1, 180)
        saveConfig()
    end,
})
uiRefs.sellInterval = sellTimerSlider
local sellTimerLabel = sellL:Label({ Text = Fn.L("sellNextOff") })
uiRefs.sellTimerLabel = sellTimerLabel

rockL = tabSetting:Section({ Side = "Left", SubTab = "Targeting & Move" })
local rockOptHdr = rockL:Header({ Name = Fn.L("hdrTargetingMove") })
Fn.addLoc(rockOptHdr, "Header", "hdrTargetingMove")
Fn.addDesc(rockL, "cardCrit", "cardCritDesc")
local critToggle = Fn.makeToggle(rockL, "cardCrit", CFG.hitCrit, function(value)
    CFG.hitCrit = value
    if not value then critFn = nil end
    saveConfig()
end)
uiRefs.hitCrit = critToggle

Fn.addDesc(rockL, "cardSpeed", "cardSpeedDesc")
local speedSlider = rockL:Slider({
    Name = Fn.L("cardSpeed"),
    Default = CFG.tweenSpeed,
    Minimum = 1,
    Maximum = 100,
    DisplayMethod = "Value",
    Precision = 0,
    Callback = function(value)
        if uiSyncing then return end
        CFG.tweenSpeed = math.clamp(math.floor(tonumber(value) or CFG.tweenSpeed), 1, 100)
        saveConfig()
    end,
})
uiRefs.tweenSpeed = speedSlider

Fn.addDesc(rockL, "cardAttackSide", "cardAttackSideDesc")
local attackSideDrop = Fn.makeSingle(rockL, "cardAttackSide", function(value)
    if value == Fn.L("valSideSide") then CFG.attackSide = "side"
    elseif value == Fn.L("valSideBottom") then CFG.attackSide = "bottom"
    else CFG.attackSide = "top" end
    saveConfig()
end)
uiRefs.attackSideDrop = attackSideDrop

Fn.addDesc(rockL, "cardAttackOffset", "cardAttackOffsetDesc")
local attackOffXInput = Fn.makeNumberInput(rockL, "cardAttackOffsetX", CFG.attackOffsetX, -50, 50, function(v)
    CFG.attackOffsetX = v
end, true)
uiRefs.attackOffsetX = attackOffXInput
local attackOffYInput = Fn.makeNumberInput(rockL, "cardAttackOffsetY", CFG.attackOffsetY, -50, 50, function(v)
    CFG.attackOffsetY = v
end, true)
uiRefs.attackOffsetY = attackOffYInput
local attackOffZInput = Fn.makeNumberInput(rockL, "cardAttackOffsetZ", CFG.attackOffsetZ, -50, 50, function(v)
    CFG.attackOffsetZ = v
end, true)
uiRefs.attackOffsetZ = attackOffZInput

uiRefs.zoneDrop = zoneDrop
uiRefs.oreDrop = oreDrop
uiRefs.skipDrop = skipDrop
uiRefs.rarityDrop = rarityDrop

Fn.addDesc(homeL, "cardMode", "cardModeDesc")
local modeDrop = Fn.makeSingle(homeL, "cardMode", function(value)
    Fn.switchMode(value == Fn.L("valMob") and "mob" or "mine")
end)
uiRefs.modeDrops[#uiRefs.modeDrops + 1] = modeDrop
local homeNote = homeL:Label({ Text = Fn.L("tabRockDesc") })
Fn.addLoc(homeNote, "Label", "tabRockDesc")

-- Farm Monster tab
local mobL = combatL
local mobHeader = mobL:Header({ Name = Fn.L("tabMonster") })
Fn.addLoc(mobHeader, "Header", "tabMonster")
local mobDescLab = mobL:Label({ Text = Fn.L("tabMonsterDesc") })
Fn.addLoc(mobDescLab, "Label", "tabMonsterDesc")

Fn.addDesc(mobL, "cardMob", "cardMobDesc")
local mobDrop = Fn.makeMulti(mobL, "cardMob", "mob")

Fn.addDesc(mobL, "cardMobZone", "cardMobZoneDesc")
local mobZoneDrop = Fn.makeMulti(mobL, "cardMobZone", "mobzone")

Fn.addDesc(mobL, "cardMobLoadout", "cardMobLoadoutDesc")
local mobLoadoutDrop = Fn.makeSingle(mobL, "cardMobLoadout", function(value)
    CFG.mobLoadout = math.clamp(math.floor(Fn.loadoutFromOption(value)), 0, 6)
    saveConfig()
end)
uiRefs.mobLoadoutDrops[#uiRefs.mobLoadoutDrops + 1] = mobLoadoutDrop

uiRefs.mobDrop = mobDrop
uiRefs.mobZoneDrop = mobZoneDrop

Boot.advance(65)
-- Addons tab
local parryL = tabMonster:Section({ Side = "Left", SubTab = "Parry & Comet" })
local addL = parryL
local addR = miscL
local hdrCombat = addL:Header({ Name = Fn.L("grpCombat") })
Fn.addLoc(hdrCombat, "Header", "grpCombat")

Fn.addDesc(addL, "cardParry", "cardParryDesc")
local parryToggle = Fn.makeToggle(addL, "cardParry", CFG.autoParry, function(value)
    CFG.autoParry = value
    if Addons.parry and Addons.parry.setEnabled then pcall(Addons.parry.setEnabled, CFG.autoParry) end
    saveConfig()
end)
uiRefs.autoParry = parryToggle

Fn.addDesc(addL, "cardParryDelay", "cardParryDelayDesc")
local parryDelayInput = Fn.makeNumberInput(addL, "cardParryDelay", CFG.parryDelayMs, 0, 2000, function(v)
    CFG.parryDelayMs = v
    if Addons.parry and Addons.parry.setDelay then pcall(Addons.parry.setDelay, CFG.parryDelayMs) end
end)
uiRefs.parryDelayMs = parryDelayInput

do
    local presentsL = tabEvent:Section({ Side = "Left", SubTab = Fn.L("tabPresents") })
    local presentsHeader = presentsL:Header({ Name = Fn.L("grpPresents") })
    Fn.addLoc(presentsHeader, "Header", "grpPresents")

    Fn.addDesc(presentsL, "cardClaimSeasonal", "cardClaimSeasonalDesc")
    local seasonalToggle = Fn.makeToggle(presentsL, "cardClaimSeasonal", CFG.autoClaimSeasonal, function(value)
        CFG.autoClaimSeasonal = value
        if Addons.claim and Addons.claim.setSeasonal then pcall(Addons.claim.setSeasonal, value) end
        saveConfig()
    end)
    uiRefs.autoClaimSeasonal = seasonalToggle

    Fn.addDesc(presentsL, "cardClaimSeasonalMinReady", "cardClaimSeasonalMinReadyDesc")
    local seasonalMinReadyInput = Fn.makeNumberInput(presentsL, "cardClaimSeasonalMinReady", CFG.autoClaimSeasonalMinReady, 1, 3, function(v)
        CFG.autoClaimSeasonalMinReady = v
        if Addons.claim and Addons.claim.setSeasonalMinReady then pcall(Addons.claim.setSeasonalMinReady, v) end
    end)
    uiRefs.autoClaimSeasonalMinReady = seasonalMinReadyInput

    Fn.addDesc(presentsL, "cardClaimSeasonalPoll", "cardClaimSeasonalPollDesc")
    local seasonalPollInput = Fn.makeNumberInput(presentsL, "cardClaimSeasonalPoll", CFG.autoClaimSeasonalPoll, 1, 60, function(v)
        CFG.autoClaimSeasonalPoll = v
        if Addons.claim and Addons.claim.setSeasonalPoll then pcall(Addons.claim.setSeasonalPoll, v) end
    end)
    uiRefs.autoClaimSeasonalPoll = seasonalPollInput

    Fn.addDesc(presentsL, "cardSanta", "cardSantaDesc")
    local santaToggle = Fn.makeToggle(presentsL, "cardSanta", CFG.autoSantaGift, function(value)
        CFG.autoSantaGift = value
        if Addons.santa and Addons.santa.setEnabled then pcall(Addons.santa.setEnabled, CFG.autoSantaGift) end
        saveConfig()
    end)
    uiRefs.autoSantaGift = santaToggle

    Fn.addDesc(presentsL, "cardSantaTimeout", "cardSantaTimeoutDesc")
    local santaTimeoutInput = Fn.makeNumberInput(presentsL, "cardSantaTimeout", CFG.santaGiftTimeout, 5, 120, function(v)
        CFG.santaGiftTimeout = v
        if Addons.santa and Addons.santa.setTimeout then pcall(Addons.santa.setTimeout, CFG.santaGiftTimeout) end
    end)
    uiRefs.santaGiftTimeout = santaTimeoutInput
end

addR = gearL
local hdrForge = addR:Header({ Name = Fn.L("grpForge") })
Fn.addLoc(hdrForge, "Header", "grpForge")

Fn.addDesc(addR, "cardForge", "cardForgeDesc")
local forgeToggle = Fn.makeToggle(addR, "cardForge", CFG.autoForge, function(value)
    CFG.autoForge = value
    if Addons.forge and Addons.forge.setEnabled then pcall(Addons.forge.setEnabled, CFG.autoForge) end
    saveConfig()
end)
uiRefs.autoForge = forgeToggle

Fn.addDesc(addR, "cardForgeType", "cardForgeTypeDesc")
local forgeTypeDrop = Fn.makeSingle(addR, "cardForgeType", function(value)
    CFG.forgeItemType = (value == "Armor" or value == "Golem") and value or "Weapon"
    if Addons.forge and Addons.forge.setItemType then pcall(Addons.forge.setItemType, CFG.forgeItemType) end
    saveConfig()
end)
uiRefs.forgeType = forgeTypeDrop

Fn.addDesc(addR, "cardForgeOres", "cardForgeOresDesc")
local forgeOresInput = Fn.makeNumberInput(addR, "cardForgeOres", CFG.forgeOresPerCraft, 3, 10, function(v)
    CFG.forgeOresPerCraft = v
    if Addons.forge and Addons.forge.setOresPerForge then pcall(Addons.forge.setOresPerForge, CFG.forgeOresPerCraft) end
end)
uiRefs.forgeOres = forgeOresInput

Fn.addDesc(addR, "cardForgeSelectOres", "cardForgeSelectOresDesc")
local forgeOreDrop = Fn.makeMulti(addR, "cardForgeSelectOres", "forgeOre")
uiRefs.forgeOreDrop = forgeOreDrop

addR = tabForge:Section({ Side = "Left", SubTab = "Forge Steps" })
local hdrForgeSteps = addR:Header({ Name = Fn.L("hdrForgeSteps") })
Fn.addLoc(hdrForgeSteps, "Header", "hdrForgeSteps")
Fn.addDesc(addR, "cardForgePerfect", "cardForgePerfectDesc")
local forgePerfectToggle = Fn.makeToggle(addR, "cardForgePerfect", CFG.forgePerfect, function(value)
    CFG.forgePerfect = value
    if Addons.forge and Addons.forge.setPerfect then pcall(Addons.forge.setPerfect, CFG.forgePerfect) end
    saveConfig()
end)
uiRefs.forgePerfect = forgePerfectToggle

Fn.addDesc(addR, "cardForgeMelt", "cardForgeMeltDesc")
local forgeMeltToggle = Fn.makeToggle(addR, "cardForgeMelt", CFG.forgeMelt, function(value)
    CFG.forgeMelt = value
    if Addons.forge and Addons.forge.setMelt then pcall(Addons.forge.setMelt, CFG.forgeMelt) end
    saveConfig()
end)
uiRefs.forgeMelt = forgeMeltToggle

Fn.addDesc(addR, "cardForgePour", "cardForgePourDesc")
local forgePourToggle = Fn.makeToggle(addR, "cardForgePour", CFG.forgePour, function(value)
    CFG.forgePour = value
    if Addons.forge and Addons.forge.setPour then pcall(Addons.forge.setPour, CFG.forgePour) end
    saveConfig()
end)
uiRefs.forgePour = forgePourToggle

Fn.addDesc(addR, "cardForgeMold", "cardForgeMoldDesc")
local forgeMoldToggle = Fn.makeToggle(addR, "cardForgeMold", CFG.forgeMold, function(value)
    CFG.forgeMold = value
    if Addons.forge and Addons.forge.setMold then pcall(Addons.forge.setMold, CFG.forgeMold) end
    saveConfig()
end)
uiRefs.forgeMold = forgeMoldToggle

Fn.addDesc(addR, "cardForgeHammer", "cardForgeHammerDesc")
local forgeHammerToggle = Fn.makeToggle(addR, "cardForgeHammer", CFG.forgeHammer, function(value)
    CFG.forgeHammer = value
    if Addons.forge and Addons.forge.setHammer then pcall(Addons.forge.setHammer, CFG.forgeHammer) end
    saveConfig()
end)
uiRefs.forgeHammer = forgeHammerToggle

Fn.addDesc(addR, "cardForgeAccept", "cardForgeAcceptDesc")
local forgeAcceptToggle = Fn.makeToggle(addR, "cardForgeAccept", CFG.forgeAccept, function(value)
    CFG.forgeAccept = value
    if Addons.forge and Addons.forge.setAccept then pcall(Addons.forge.setAccept, CFG.forgeAccept) end
    saveConfig()
end)
uiRefs.forgeAccept = forgeAcceptToggle

addR = miscL
local hdrClaim = addR:Header({ Name = Fn.L("grpClaim") })
Fn.addLoc(hdrClaim, "Header", "grpClaim")

Fn.addDesc(addR, "cardClaimCodex", "cardClaimCodexDesc")
local claimCodexToggle = Fn.makeToggle(addR, "cardClaimCodex", CFG.autoClaimCodex, function(value)
    CFG.autoClaimCodex = value
    if Addons.claim and Addons.claim.setCodex then pcall(Addons.claim.setCodex, value) end
    saveConfig()
end)
uiRefs.autoClaimCodex = claimCodexToggle

Fn.addDesc(addR, "cardClaimMail", "cardClaimMailDesc")
local claimMailToggle = Fn.makeToggle(addR, "cardClaimMail", CFG.autoClaimMail, function(value)
    CFG.autoClaimMail = value
    if Addons.claim and Addons.claim.setMail then pcall(Addons.claim.setMail, value) end
    saveConfig()
end)
uiRefs.autoClaimMail = claimMailToggle

Fn.addDesc(addR, "cardClaimLevel", "cardClaimLevelDesc")
local claimLevelToggle = Fn.makeToggle(addR, "cardClaimLevel", CFG.autoClaimLevel, function(value)
    CFG.autoClaimLevel = value
    if Addons.claim and Addons.claim.setLevel then pcall(Addons.claim.setLevel, value) end
    saveConfig()
end)
uiRefs.autoClaimLevel = claimLevelToggle

Fn.addDesc(addR, "cardClaimMedal", "cardClaimMedalDesc")
local claimMedalToggle = Fn.makeToggle(addR, "cardClaimMedal", CFG.autoClaimMedal, function(value)
    CFG.autoClaimMedal = value
    if Addons.claim and Addons.claim.setMedal then pcall(Addons.claim.setMedal, value) end
    saveConfig()
end)
uiRefs.autoClaimMedal = claimMedalToggle

Fn.addDesc(addR, "cardClaimQuestBoard", "cardClaimQuestBoardDesc")
local claimQuestBoardToggle = Fn.makeToggle(addR, "cardClaimQuestBoard", CFG.autoClaimQuestBoard, function(value)
    CFG.autoClaimQuestBoard = value
    if Addons.claim and Addons.claim.setQuestBoard then pcall(Addons.claim.setQuestBoard, value) end
    saveConfig()
end)
uiRefs.autoClaimQuestBoard = claimQuestBoardToggle

Fn.addDesc(addR, "cardClaimInterval", "cardClaimIntervalDesc")
local claimIntervalInput = Fn.makeNumberInput(addR, "cardClaimInterval", CFG.claimInterval, 5, 600, function(v)
    CFG.claimInterval = v
    if Addons.claim and Addons.claim.setInterval then pcall(Addons.claim.setInterval, v) end
end)
uiRefs.claimInterval = claimIntervalInput

local claimMore = {
    { ui = "autoClaimDaily", card = "cardClaimDaily", desc = "cardClaimDailyDesc", cfg = "autoClaimDaily", setter = "setDaily" },
    { ui = "autoClaimAltar", card = "cardClaimAltar", desc = "cardClaimAltarDesc", cfg = "autoClaimAltar", setter = "setAltar" },
    { ui = "autoClaimGroup", card = "cardClaimGroup", desc = "cardClaimGroupDesc", cfg = "autoClaimGroup", setter = "setGroup" },
    { ui = "autoClaimReturning", card = "cardClaimReturning", desc = "cardClaimReturningDesc", cfg = "autoClaimReturning", setter = "setReturning" },
}
for _, c in ipairs(claimMore) do
    Fn.addDesc(addR, c.card, c.desc)
    local t = Fn.makeToggle(addR, c.card, CFG[c.cfg], function(value)
        CFG[c.cfg] = value
        if Addons.claim and Addons.claim[c.setter] then pcall(Addons.claim[c.setter], value) end
        saveConfig()
    end)
    uiRefs[c.ui] = t
end

addR = tabDungeon:Section({ Side = "Left", SubTab = "Dungeon" })
local hdrDungeon = addR:Header({ Name = Fn.L("grpDungeon") })
Fn.addLoc(hdrDungeon, "Header", "grpDungeon")

Fn.addDesc(addR, "cardDungeon", "cardDungeonDesc")
local dungeonToggle = Fn.makeToggle(addR, "cardDungeon", CFG.autoDungeon, function(value)
    CFG.autoDungeon = value
    if Addons.dungeon and Addons.dungeon.setEnabled then pcall(Addons.dungeon.setEnabled, value) end
    saveConfig()
end)
uiRefs.autoDungeon = dungeonToggle

Fn.addDesc(addR, "cardDungeonIndex", "cardDungeonIndexDesc")
local dungeonIndexInput = Fn.makeNumberInput(addR, "cardDungeonIndex", CFG.dungeonIndex, 1, 2, function(v)
    CFG.dungeonIndex = v
    if Addons.dungeon and Addons.dungeon.setIndex then pcall(Addons.dungeon.setIndex, v) end
end)
uiRefs.dungeonIndex = dungeonIndexInput

Fn.addDesc(addR, "cardDungeonTier", "cardDungeonTierDesc")
local dungeonTierInput = Fn.makeNumberInput(addR, "cardDungeonTier", CFG.dungeonTier, 1, 10, function(v)
    CFG.dungeonTier = v
    if Addons.dungeon and Addons.dungeon.setTier then pcall(Addons.dungeon.setTier, v) end
end)
uiRefs.dungeonTier = dungeonTierInput

Fn.addDesc(addR, "cardDungeonDelay", "cardDungeonDelayDesc")
local dungeonDelayInput = Fn.makeNumberInput(addR, "cardDungeonDelay", CFG.dungeonDelay, 3, 120, function(v)
    CFG.dungeonDelay = v
    if Addons.dungeon and Addons.dungeon.setDelay then pcall(Addons.dungeon.setDelay, v) end
end)
uiRefs.dungeonDelay = dungeonDelayInput

Fn.addDesc(addR, "cardDungeonStay", "cardDungeonStayDesc")
local dungeonStayInput = Fn.makeNumberInput(addR, "cardDungeonStay", CFG.dungeonStay, 5, 600, function(v)
    CFG.dungeonStay = v
    if Addons.dungeon and Addons.dungeon.setStay then pcall(Addons.dungeon.setStay, v) end
end)
uiRefs.dungeonStay = dungeonStayInput

local dungeonLeaveBtn = addR:Button({
    Name = Fn.L("cardDungeonLeave"),
    Callback = function()
        if Addons.dungeon and Addons.dungeon.leave then
            local ok, err = Addons.dungeon.leave()
            print("[AutoDungeon] leave ok=" .. tostring(ok) .. " " .. tostring(err))
        end
    end,
})
Fn.addLoc(dungeonLeaveBtn, "Button", "cardDungeonLeave")


-- [AutoFrostbound] Standalone module (แทนที่ระบบ Frostbound เดิมใน Addons.raid)
Addons.frostbound = (function()
--[[
    AutoFrostbound.lua — Standalone Auto Frostbound Workshop
    - ทำงานแยกเป็นอิสระ 100% ไม่ยุ่งกับ main farm หรือ Addons.raid
    - ขั้นตอนการทำงาน:
      1) เช็ค PlaceId == 84980181568016 ถ้ายังไม่อยู่ในดันเจี้ยน -> สร้างห้องผ่าน MatchmakingService.RF.Search
      2) บินไป Sleigh -> คอยตีมอนรอบๆ -> หมดมอนบินกลับไปที่ Sleigh -> รอ % ครบ 100 และมอนตายหมด
      3) บินไป Christmas Tree -> ไล่ตีมอนที่เกิดเรื่อยๆ -> หมดมอนบินกลับต้นคริสต์มาส -> รอเวลาหมดและมอนตายหมด
      4) บินไปประตูห้องบอส -> ตีบอส Lava Golem (รองรับชื่อที่มีเลขต่อท้ายเปลี่ยนทุกรอบ เช่น Lava Golem234)
      5) หลังบอสตาย -> โหวต Retry ผ่าน RaidService.RF.Vote("Retry") แล้ววนเริ่มรอบใหม่
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local FROSTBOUND_PLACE_ID = 84980181568016
local DUNGEON_NAME = "Frostbound Workshop"
local LOG_PREFIX = "[AutoFrostbound]"

----------------------------------------------------------------
-- Config (ปรับค่าได้จาก UI หรือผ่าน API ด้านล่าง)
----------------------------------------------------------------
local Config = {
    enabled = false,
    difficulty = 2,      -- 1 = Normal, 2 = Hard
    partySize = 1,       -- 1 - 4 คน (default 1)
    autoRetry = true,    -- โหวต Retry อัตโนมัติหลังจบบอส

    flySpeed = 75,       -- ความเร็วในการบิน (studs/s)
    flyHeight = 4,       -- ความสูงเหนือเป้าหมายตอนบินเข้าตี (studs)
    attackDist = 10,     -- ระยะเข้าตี
    sleighMobRadius = 10, -- ระยะเช็คมอนรอบจุดยืนรอ (1 - 10 studs)
    sleighHoldPos = Vector3.new(0, 5, 0), -- จุดสำรองถ้าหา Sleigh จริงไม่เจอ (ปกติบินไปตำแหน่ง Sleigh จาก Sleigh, Path.Sleigh)
    mobSearchRadius = 400,
    swingDelay = 0.15,   -- หน่วงต่อจังหวะตี
    stageMaxSec = 600,   -- timeout สูงสุดต่อ stage (วินาที)
    matchmakingRetrySec = 5,
    onStatus = nil,      -- optional callback function(text)
}

----------------------------------------------------------------
-- State
----------------------------------------------------------------
local lp = Players.LocalPlayer
local alive = true
local runGen = 0
local charGen = 0
local activeTween = nil
local moveValue = nil
local FROSTBOUND_RENDER_STEP = "ForgeFrostboundMovement"
local currentStatus = "Idle"
local charConn = nil

local function log(msg)
    print(LOG_PREFIX .. " " .. tostring(msg))
end

function Fn.logWarn(msg)
    warn(LOG_PREFIX .. " " .. tostring(msg))
end

local function setStatus(text)
    currentStatus = tostring(text or "Idle")
    if type(Config.onStatus) == "function" then
        local ok, err = pcall(Config.onStatus, currentStatus)
        if not ok then
            Fn.logWarn("onStatus callback error: " .. tostring(err))
        end
    end
end

function Fn.isRunning(myGen)
    return alive and Config.enabled and (myGen == nil or myGen == runGen)
end

----------------------------------------------------------------
-- Character helpers (nil-safe + รองรับ respawn)
----------------------------------------------------------------
function Fn.getCharacter()
    return lp and lp.Character or nil
end

function Fn.getHRP()
    local char = Fn.getCharacter()
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if root and root:IsA("BasePart") then
        return root
    end
    return nil
end

local function getHumanoid()
    local char = Fn.getCharacter()
    return char and char:FindFirstChildOfClass("Humanoid") or nil
end

function Fn.isPlayerAlive()
    local hum = getHumanoid()
    local root = Fn.getHRP()
    return hum ~= nil and root ~= nil and hum.Health > 0
end

function Fn.waitForCharacter(myGen, timeoutSec)
    local deadline = os.clock() + (timeoutSec or 15)
    while Fn.isRunning(myGen) and os.clock() < deadline do
        if Fn.isPlayerAlive() then
            return true
        end
        task.wait(0.25)
    end
    return Fn.isPlayerAlive()
end

----------------------------------------------------------------
-- Tween / Fly & Noclip (Standalone ไม่พึ่ง Addons.ms)
----------------------------------------------------------------
local function cancelTween()
    if activeTween then
        local t = activeTween
        activeTween = nil
        pcall(function() t:Cancel() end)
    end
    RunService:UnbindFromRenderStep(FROSTBOUND_RENDER_STEP)
    if moveValue then
        moveValue:Destroy()
        moveValue = nil
    end
end

function Fn.stopNoclip()
    Addons.collision.setEnabled("frostbound", false)
end

function Fn.startNoclip()
    Addons.collision.setEnabled("frostbound", true)
end

local function faceTo(targetPos)
    local root = Fn.getHRP()
    if not (root and targetPos) then return end
    local p = root.Position
    local flat = Vector3.new(targetPos.X, p.Y, targetPos.Z)
    if (flat - p).Magnitude > 0.1 then
        root.CFrame = CFrame.lookAt(p, flat)
    end
end

-- exactPos = true -> บินไปที่พิกัดเป๊ะๆ ไม่บวก flyHeight (ใช้กับจุดยืนรอ Sleigh)
local function flyTo(targetPos, stopDist, timeoutSec, myGen, shouldContinue, exactPos)
    if not targetPos or regenActive then return false end
    local root = Fn.getHRP()
    if not root then return false end

    local myCharGen = charGen
    local goalPos = exactPos and targetPos or (targetPos + Vector3.new(0, Config.flyHeight or 0, 0))
    local stopR = stopDist or Config.attackDist or 8
    local dist = (root.Position - goalPos).Magnitude
    if dist <= stopR then
        return true
    end

    cancelTween()
    local ms = Addons.ms
    if ms and ms.cancelTween then pcall(ms.cancelTween) end
    local move = Instance.new("CFrameValue")
    move.Value = root.CFrame
    local speed = math.max(10, tonumber(Config.flySpeed) or 75)
    local estTime = math.max(0.15, dist / speed)
    local maxSec = math.max(timeoutSec or 15, estTime + 2)
    local t0 = os.clock()

    local info = TweenInfo.new(estTime, Enum.EasingStyle.Linear, Enum.EasingDirection.Out)
    local okCreate, tw = pcall(function()
        return TweenService:Create(move, info, { Value = CFrame.new(goalPos) * root.CFrame.Rotation })
    end)
    if not okCreate or not tw then
        move:Destroy()
        Fn.logWarn("TweenService:Create failed: " .. tostring(tw))
        return false
    end

    activeTween, moveValue = tw, move
    local lastPosition = root.Position
    RunService:BindToRenderStep(FROSTBOUND_RENDER_STEP, Enum.RenderPriority.Camera.Value - 1, function()
        if activeTween ~= tw or not Fn.isRunning(myGen) or charGen ~= myCharGen or hoverCF or regenActive then return end
        local curRoot = Fn.getHRP()
        if not curRoot or not curRoot.Parent then return end
        -- เกมย้ายตัวจริงต้องปล่อยสิทธิ์ ไม่ดึงกลับไปที่ตำแหน่งค้าง
        if (curRoot.Position - lastPosition).Magnitude > 6 then cancelTween(); return end
        curRoot.CFrame = move.Value
        lastPosition = curRoot.Position
        pcall(function()
            curRoot.AssemblyLinearVelocity = Vector3.zero
            curRoot.AssemblyAngularVelocity = Vector3.zero
        end)
    end)
    local okPlay, errPlay = pcall(function() tw:Play() end)
    if not okPlay then
        cancelTween()
        Fn.logWarn("Tween:Play failed: " .. tostring(errPlay))
        return false
    end

    local arrived = false
    local curRoot = root
    while Fn.isRunning(myGen) and charGen == myCharGen and os.clock() - t0 < maxSec do
        if activeTween ~= tw or hoverCF or regenActive then break end
        if shouldContinue and not shouldContinue() then
            break
        end
        curRoot = Fn.getHRP()
        if not curRoot then break end
        if (curRoot.Position - goalPos).Magnitude <= stopR then
            arrived = true
            break
        end
        task.wait(0.05)
    end

    if activeTween == tw then
        if arrived then
            -- ค้างที่ปลายทางจนไปต่อหรือหยุด ไม่ปล่อยตกแล้วบินกลับซ้ำ
            pcall(function() tw:Cancel() end)
            move.Value = curRoot.CFrame
        else
            cancelTween()
        end
    end
    return arrived
end

----------------------------------------------------------------
-- Knit Remote Helpers
----------------------------------------------------------------
local function getKnitRF(serviceName, rfName)
    return Fn.getRemote(serviceName, rfName)
end

-- เรียก Knit RF แบบทั่วไป (ใช้กับ ChooseTier / Search / Respond / Enter)
-- คืน ok (เรียกได้ไหม ไม่ error) กับ res (ค่าที่เซิร์ฟเวอร์ตอบ)
function Fn.invokeRF(serviceName, rfName, ...)
    local rf = getKnitRF(serviceName, rfName)
    if not rf then
        Fn.logWarn((serviceName .. "." .. rfName .. " not found"))
        return false, "not found"
    end
    local ok, res = invokeWithTimeout(rf, 8, ...)
    if not ok then
        Fn.logWarn((serviceName .. "." .. rfName .. " error: " .. tostring(res)))
        return false, res
    end
    log((serviceName .. "." .. rfName .. " -> " .. tostring(res)))
    return true, res
end

function Fn.invokeMatchmakingSearch()
    local rf = getKnitRF("MatchmakingService", "Search")
    if not rf then
        return false, "MatchmakingService.RF.Search not found"
    end
    local diff = math.clamp(math.floor(tonumber(Config.difficulty) or 2), 1, 2)
    local size = math.clamp(math.floor(tonumber(Config.partySize) or 1), 1, 4)
    local ok, res = invokeWithTimeout(rf, 8, DUNGEON_NAME, diff, size, 0)
    if not ok then
        Fn.logWarn("Matchmaking Search error: " .. tostring(res))
        return false, res
    end
    log(("Matchmaking Search(%s, diff=%d, size=%d, 0) -> %s"):format(DUNGEON_NAME, diff, size, tostring(res)))
    local accepted = (res == true) or (type(res) == "table" and res[1] == true)
    return accepted, res
end

function Fn.invokeRaidRetry()
    local rf = getKnitRF("RaidService", "Vote")
    if not rf then
        return false, "RaidService.RF.Vote not found"
    end
    local ok, res = invokeWithTimeout(rf, 8, "Retry")
    if not ok then
        Fn.logWarn("RaidService Vote(Retry) error: " .. tostring(res))
        return false, res
    end
    log("RaidService Vote(Retry) -> " .. tostring(res))
    return (res == true) or (type(res) == "table" and res[1] == true), res
end

----------------------------------------------------------------
-- Combat Helpers (Standalone)
----------------------------------------------------------------
local function equipWeapon()
    local held = Fn.getTool()
    if held then return held end
    for _, item in ipairs(Fn.allTools()) do
        if Fn.equipTool(item, 0) then return item end
    end
    return nil
end

function Fn.attackWeapon()
    local rf = getKnitRF("ToolService", "ToolActivated")
    if rf then
        local ok, err = invokeWithTimeout(rf, 8, "Weapon")
        if not ok then
            Fn.logWarn("ToolActivated error: " .. tostring(err))
        end
    end
    local tool = equipWeapon()
    if tool then
        pcall(function() tool:Activate() end)
    end
end


----------------------------------------------------------------
-- Mob / Boss Detection (รองรับ Status.Dead ใน Workspace.Living)
----------------------------------------------------------------
local function modelPart(m)
    if not m then return nil end
    if m:IsA("BasePart") then return m end
    local hrpPart = m:FindFirstChild("HumanoidRootPart", true)
    if hrpPart and hrpPart:IsA("BasePart") then return hrpPart end
    local torso = m:FindFirstChild("LowerTorso", true) or m:FindFirstChild("Torso", true)
    if torso and torso:IsA("BasePart") then return torso end
    return m:FindFirstChildWhichIsA("BasePart", true)
end

function Fn.isMobAlive(m)
    if not (m and m.Parent) then return false end
    if Players:GetPlayerFromCharacter(m) then return false end

    local status = m:FindFirstChild("Status")
    local deadVal = status and status:FindFirstChild("Dead")
    if deadVal and deadVal:IsA("BoolValue") and deadVal.Value == true then
        return false
    end

    local hum = m:FindFirstChildOfClass("Humanoid")
    if not hum then return false end
    return hum.Health > 0
end

function Fn.getAliveMobs(originPos, maxRadius)
    local living = Workspace:FindFirstChild("Living")
    if not living then return {} end

    local list = {}
    local r = maxRadius or Config.mobSearchRadius or 400
    for _, m in ipairs(living:GetChildren()) do
        if m:IsA("Model") and Fn.isMobAlive(m) then
            local p = modelPart(m)
            if p then
                local dist = originPos and (p.Position - originPos).Magnitude or 0
                if not originPos or dist <= r then
                    list[#list + 1] = { model = m, part = p, dist = dist }
                end
            end
        end
    end
    table.sort(list, function(a, b) return a.dist < b.dist end)
    return list
end

function Fn.findNearestMob(originPos, maxRadius)
    local list = Fn.getAliveMobs(originPos, maxRadius)
    if list[1] then
        return list[1].model, list[1].part
    end
    return nil, nil
end

function Fn.findBossLavaGolem()
    local living = Workspace:FindFirstChild("Living")
    if not living then return nil, nil end

    -- ชื่อบอสมีเลขต่อท้ายเปลี่ยนทุกรอบ (เช่น Lava Golem234) -> เทียบแบบขึ้นต้น "lava golem" + ตัวเลข
    local function isLavaGolemName(m)
        local nameLower = tostring(m.Name):lower()
        local hum = m:FindFirstChildOfClass("Humanoid")
        local dispLower = hum and tostring(hum.DisplayName):lower() or ""
        for _, s in ipairs({ nameLower, dispLower }) do
            if s:match("^lava golem%s*%d*$") or s:match("^lavagolem%s*%d*$") then
                return true
            end
        end
        return false
    end

    local fallback = nil
    for _, m in ipairs(living:GetChildren()) do
        if m:IsA("Model") and Fn.isMobAlive(m) then
            if isLavaGolemName(m) then
                return m, modelPart(m)
            end
            if not fallback then
                local nameLower = tostring(m.Name):lower()
                local hum = m:FindFirstChildOfClass("Humanoid")
                local dispLower = hum and tostring(hum.DisplayName):lower() or ""
                if nameLower:find("lava golem", 1, true) or dispLower:find("lava golem", 1, true) then
                    fallback = m
                end
            end
        end
    end
    if fallback then
        return fallback, modelPart(fallback)
    end

    return nil, nil
end

----------------------------------------------------------------
-- Stage Objects & Objective Trackers (ตาม path ที่ระบุ)
----------------------------------------------------------------
function Fn.getFrostboundMap()
    local ok, stage = pcall(function()
        return Workspace.RaidLevels["1"].Map["Stage 1"]
    end)
    if ok and stage then
        return stage
    end
    return nil
end

function Fn.inFrostboundPlace()
    return game.PlaceId == FROSTBOUND_PLACE_ID
end

function Fn.getSleighPart()
    local ok, obj = pcall(function()
        return Workspace.RaidLevels["1"].Map["Stage 1"]["Sleigh, Path"].Sleigh
    end)
    if not ok or not obj then return nil end
    return modelPart(obj)
end

function Fn.getSleighCenter()
    local ok, obj = pcall(function()
        return Workspace.RaidLevels["1"].Map["Stage 1"]["Sleigh, Path"].Sleigh
    end)
    if not ok or not obj then return nil end
    if obj:IsA("Model") then
        local okBB, cf = pcall(function() return obj:GetBoundingBox() end)
        if okBB and cf then return cf.Position end
        local okPv, pv = pcall(function() return obj:GetPivot() end)
        if okPv and pv then return pv.Position end
    end
    local p = modelPart(obj)
    return p and p.Position or nil
end

-- ตำแหน่ง Sleigh สำหรับ escort: ใช้ Part "Cube.022" ใน Sleigh ตาม path ที่ Garnt ให้ไว้
-- (path: Workspace.RaidLevels["1"].Map["Stage 1"]["Sleigh, Path"].Sleigh["Cube.022"])
-- ถ้าหาไม่เจอค่อย fallback ไป getSleighCenter() (bounding box ของ model)
function Fn.getSleighCubePos()
    local ok, pos = pcall(function()
        local cube = Workspace.RaidLevels["1"].Map["Stage 1"]["Sleigh, Path"].Sleigh["Cube.022"]
        if cube and cube:IsA("BasePart") then
            return cube.Position
        end
        return nil
    end)
    if ok and pos then return pos end
    return Fn.getSleighCenter()
end

-- เช็คลูกศรชี้นำ MoldWay.Arrows.EdgeArrow (ปรากฏเมื่อจบ quest Sleigh / ต้นคริสต์มาส)
function Fn.getEdgeArrow()
    local ok, arrow = pcall(function()
        local pg = lp and lp:FindFirstChildOfClass("PlayerGui")
        local mw = pg and pg:FindFirstChild("MoldWay")
        local arrows = mw and mw:FindFirstChild("Arrows")
        return arrows and arrows:FindFirstChild("EdgeArrow") or nil
    end)
    if ok and arrow then
        return arrow
    end
    return nil
end

function Fn.isEdgeArrowActive()
    local arrow = Fn.getEdgeArrow()
    if not arrow then return false end
    local sg = arrow:FindFirstAncestorOfClass("ScreenGui")
    if sg and sg.Enabled == false then
        return false
    end
    if arrow:IsA("GuiObject") then
        if arrow.Visible then
            return true
        end
    end
    -- เผื่อกรณีลูกศรแสดงผ่าน child GuiObject ข้างใน
    for _, d in ipairs(arrow:GetDescendants()) do
        if d:IsA("GuiObject") and d.Visible then
            if d:IsA("ImageLabel") or d:IsA("ImageButton") then
                if d.ImageTransparency < 0.99 then return true end
            else
                return true
            end
        end
    end
    return false
end

-- ตำแหน่งของต้นคริสต์มาส: ใช้ Cube ของ children ตัวที่ 5 (ตามที่ Garnt ให้ path ไว้) เป็นหลัก
-- ถ้าหา Cube ไม่เจอค่อย fallback ไป pivot ของ model
function Fn.getChristmasTreePos()
    local okCube, cubePos = pcall(function()
        local tree = Workspace.RaidLevels["1"].Map["Stage 1"].Environment.Trees["Christmas Tree"]
        local fifth = tree:GetChildren()[5]
        local cube = fifth and (fifth:IsA("BasePart") and fifth or fifth:FindFirstChild("Cube"))
        if cube and cube:IsA("BasePart") then
            return cube.Position
        end
        return nil
    end)
    if okCube and cubePos then return cubePos end

    local ok, tree = pcall(function()
        return Workspace.RaidLevels["1"].Map["Stage 1"].Environment.Trees["Christmas Tree"]
    end)
    if not ok or not tree then return nil end
    if tree:IsA("Model") then
        local okPv, cf = pcall(function() return tree:GetPivot() end)
        if okPv and cf then return cf.Position end
    end
    -- เผื่อ Christmas Tree เป็น Part หรือ Folder ไม่ใช่ Model
    local p = modelPart(tree)
    return p and p.Position or nil
end

function Fn.getBossDoorPart()
    local ok, obj = pcall(function()
        return Workspace.RaidLevels["1"].Map["Stage 1"].Terrain.Meshes.Stone:GetChildren()[2].Folder.Door
    end)
    if not ok or not obj then return nil end
    return modelPart(obj)
end

-- ตำแหน่งเป้าหมาย Stage 4 เมื่อ tracker ขึ้น "Go through the frozen cave"
-- path: Terrain.Meshes.Stone:GetChildren()[2].Folder.Door.DoorAnim.Right:GetChildren()[2]:GetChildren()[8]
function Fn.getFrozenCavePos()
    local ok, pos = pcall(function()
        local part = Workspace.RaidLevels["1"].Map["Stage 1"].Terrain.Meshes.Stone:GetChildren()[2].Folder.Door.DoorAnim.Right:GetChildren()[2]:GetChildren()[8]
        if not part then return nil end
        if part:IsA("BasePart") then return part.Position end
        local p = modelPart(part)
        return p and p.Position or nil
    end)
    if ok and pos then return pos end
    return nil
end

-- จุดรอบอสเกิด Stage 4: พื้นที่ Stone:GetChildren()[199] (uneven terrain)
function Fn.getBossSpawnAreaPos()
    local ok, pos = pcall(function()
        local part = Workspace.RaidLevels["1"].Map["Stage 1"].Terrain.Meshes.Stone:GetChildren()[199]
        if not part then return nil end
        if part:IsA("BasePart") then return part.Position end
        local p = modelPart(part)
        return p and p.Position or nil
    end)
    if ok and pos then return pos end
    return nil
end

-- จุดที่ใช้บินเข้าตีบอส Lava Golem: <Boss>.LavaGolem.UpperTorsoScarf
function Fn.getBossAttackPart(boss)
    if not boss then return nil end
    local ok, part = pcall(function()
        local golem = boss:FindFirstChild("LavaGolem")
        if golem then
            local scarf = golem:FindFirstChild("UpperTorsoScarf")
            if scarf and scarf:IsA("BasePart") then return scarf end
        end
        local scarf = boss:FindFirstChild("UpperTorsoScarf", true)
        if scarf and scarf:IsA("BasePart") then return scarf end
        return nil
    end)
    if ok and part then return part end
    return modelPart(boss)
end

function Fn.getObjectivesContainer()
    local ok, objs = pcall(function()
        return lp.PlayerGui.Main.Screen.Tracker.Body.Focus.Objectives
    end)
    if ok and objs then
        return objs
    end
    return nil
end

function Fn.readObjectiveText(inst)
    if not inst then return nil end
    if inst:IsA("TextLabel") or inst:IsA("TextBox") then
        return tostring(inst.Text or "")
    end
    local lbl = inst:FindFirstChildWhichIsA("TextLabel", true)
    if lbl then
        return tostring(lbl.Text or "")
    end
    return nil
end

-- ขั้นที่ 2: อ่าน % ของ Sleigh จาก ObjectiveRow.Count
function Fn.getSleighPercent()
    local ok, countObj = pcall(function()
        return lp.PlayerGui.Main.Screen.Tracker.Body.Focus.Objectives.ObjectiveRow.Count
    end)
    if not ok or not countObj then return nil, "" end
    local text = Fn.readObjectiveText(countObj) or ""
    local num = tonumber(text:match("(%d+)"))
    return num, text
end

-- ขั้นที่ 2: อ่านข้อความเควสจาก ObjectiveRow.Text (เช่น "Go to big door")
function Fn.getObjectiveRowText()
    local ok, textObj = pcall(function()
        return lp.PlayerGui.Main.Screen.Tracker.Body.Focus.Objectives.ObjectiveRow.Text
    end)
    if not ok or not textObj then return "" end
    return Fn.readObjectiveText(textObj) or ""
end

function Fn.isGoToBigDoorText(text)
    if not text or text == "" then return false end
    local lower = tostring(text):lower()
    return lower:find("go to big door", 1, true) ~= nil
        or lower:find("big door", 1, true) ~= nil
end

-- รวมข้อความ objective ทุกตัวใน Objectives (อ่าน ContentText ก่อน แล้วค่อย Text/Value) เป็นตัวพิมพ์เล็ก
-- path: Players.<you>.PlayerGui.Main.Screen.Tracker.Body.Focus.Objectives (= lp.PlayerGui.Main.Screen.Tracker.Body.Focus.Objectives)
-- cache รายการ descendant + ข้อความล่าสุดของ Objectives ต่อ container (เกมสร้าง/ลบ row ใหม่ตอน Retry)
-- throttle ให้อ่าน UI ถี่สุด ~4 ครั้ง/วิ (เดิม flyTo shouldContinue เรียกทุก 0.05 วิ = 20 ครั้ง/วิ)
local objDescsCache = { obj = nil, descs = nil, conns = nil, text = "", at = 0 }
local OBJ_TEXT_MIN_INTERVAL = 0.25

function Fn.getObjectivesText()
    local objs = Fn.getObjectivesContainer()
    if not objs then return "" end

    local cache = objDescsCache
    local now = os.clock()
    if cache.obj == objs and cache.descs and (now - cache.at) < OBJ_TEXT_MIN_INTERVAL then
        return cache.text
    end
    cache.at = now
    if cache.obj ~= objs then
        if cache.conns then
            for _, c in ipairs(cache.conns) do pcall(function() c:Disconnect() end) end
        end
        cache.obj = objs
        cache.descs = nil
        cache.conns = {}
        local function invalidate() cache.descs = nil end
        local ok1, c1 = pcall(function() return objs.DescendantAdded:Connect(invalidate) end)
        local ok2, c2 = pcall(function() return objs.DescendantRemoving:Connect(invalidate) end)
        if ok1 and c1 then cache.conns[#cache.conns + 1] = c1 end
        if ok2 and c2 then cache.conns[#cache.conns + 1] = c2 end
    end
    if not cache.descs then
        local okD, descs = pcall(function() return objs:GetDescendants() end)
        cache.descs = (okD and type(descs) == "table") and descs or {}
    end

    local parts = {}
    local function addText(inst)
        if not inst then return end
        pcall(function()
            local okC, ct = pcall(function() return inst.ContentText end)
            if okC and type(ct) == "string" and ct ~= "" then parts[#parts + 1] = ct end
            if inst:IsA("TextLabel") or inst:IsA("TextBox") then
                local t = inst.Text
                if type(t) == "string" and t ~= "" then parts[#parts + 1] = t end
            elseif inst:IsA("StringValue") then
                local v = inst.Value
                if type(v) == "string" and v ~= "" then parts[#parts + 1] = v end
            end
        end)
    end
    addText(objs)
    for _, d in ipairs(cache.descs) do addText(d) end
    cache.text = table.concat(parts, " | "):lower()
    local dt = os.clock() - now
    if dt > 1 then
        Fn.logWarn(("getObjectivesText ใช้เวลา %.2fs (descs=%d)"):format(dt, #cache.descs))
    end
    return cache.text
end

function Fn.isGetCloseSleighText(text)
    if not text or text == "" then return false end
    local lower = tostring(text):lower()
    return lower:find("get close to the sleigh", 1, true) ~= nil
        or lower:find("close to the sleigh", 1, true) ~= nil
end

function Fn.isEnemiesBlockingText(text)
    if not text or text == "" then return false end
    local lower = tostring(text):lower()
    return lower:find("enemies are blocking", 1, true) ~= nil
        or lower:find("blocking the sleigh", 1, true) ~= nil
end

function Fn.isGoThroughBigDoorsText(text)
    if not text or text == "" then return false end
    -- ต้องเป็น "go through the big door(s)" เท่านั้น
    -- คำว่า big door เฉยๆ (เช่นข้อความขั้น 2 "Go to big door") ไม่ใช่ข้อความขั้น 3
    return tostring(text):lower():find("go through the big door", 1, true) ~= nil
end

function Fn.isGoThroughFrozenCaveText(text)
    if not text or text == "" then return false end
    return tostring(text):lower():find("go through the frozen cave", 1, true) ~= nil
end

-- ข้อความ Stage 3: "Hold out until the attack ends" = กำลังป้องกัน Christmas Tree อยู่ (แปลว่าอยู่ใน stage 3 แล้ว)
function Fn.isHoldOutText(text)
    if not text or text == "" then return false end
    local lower = tostring(text):lower()
    return lower:find("hold out until the attack ends", 1, true) ~= nil
        or lower:find("hold out", 1, true) ~= nil
end

-- ข้อความ Stage 5: "Workshop Save..." (เช่น "Workshop Saved!") = จบบอสแล้ว พร้อมโหวต Retry
function Fn.isWorkshopSaveText(text)
    if not text or text == "" then return false end
    local lower = tostring(text):lower()
    return lower:find("workshop save", 1, true) ~= nil
        or lower:find("workshop has been saved", 1, true) ~= nil
        or lower:find("workshop is saved", 1, true) ~= nil
end

-- ตรวจว่าตอนนี้อยู่ stage ไหนจาก ContentText ใน tracker (lp.PlayerGui.Main.Screen.Tracker.Body.Focus.Objectives)
-- คืน (stage, text):
--   1    = ยังไม่มีข้อความ Objective (เพิ่งเข้า/รอ tracker)
--   nil  = มีข้อความแต่ไม่ตรงกับ stage ที่รู้จัก
--   2    = Sleigh ("Get close to the sleigh...", "Enemies are blocking the sleigh!")
--   3    = Christmas Tree ("Go through the big doors", "Hold out until the attack ends")
--   4    = Frozen Cave / Lava Golem ("Go through the frozen cave")
--   5    = จบบอส ("Workshop Save...")
function Fn.detectStageFromTracker()
    local text = Fn.getObjectivesText()
    if text == "" then return 1, text end
    if Fn.isWorkshopSaveText(text) then return 5, text end
    if Fn.isGoThroughFrozenCaveText(text) then return 4, text end
    if Fn.isHoldOutText(text) then return 3, text end
    if Fn.isGetCloseSleighText(text) or Fn.isEnemiesBlockingText(text) then return 2, text end
    if Fn.isGoThroughBigDoorsText(text) then return 3, text end
    return nil, text
end

-- ขั้นที่ 3: อ่านตัวจับเวลาจาก Objectives:GetChildren()[2].Count
-- คืน nil ถ้า Count ว่าง (เกมล้างข้อความทิ้งหลังเวลาหมด) ไม่งั้นจะค้างใน stage 3 เพราะได้ "" ตลอด
function Fn.getTreeTimerText()
    local ok, countObj = pcall(function()
        local objs = lp.PlayerGui.Main.Screen.Tracker.Body.Focus.Objectives
        local row2 = objs:GetChildren()[2]
        return row2 and row2:FindFirstChild("Count") or nil
    end)
    if not ok or not countObj then return nil end
    local text = Fn.readObjectiveText(countObj)
    if text == nil then return nil end
    text = tostring(text):gsub("^%s+", ""):gsub("%s+$", "")
    if text == "" then return nil end
    return text
end

function Fn.isTimerFinished(text)
    if not text then return false end
    local trimmed = text:gsub("^%s+", ""):gsub("%s+$", "")
    if trimmed == "" then return false end

    -- รูปแบบ MM:SS เช่น 0:00, 00:00
    local mm, ss = trimmed:match("^(%d+):(%d+)$")
    if mm and ss then
        return (tonumber(mm) == 0 and tonumber(ss) == 0)
    end

    -- รูปแบบวินาที เช่น 0s, 0
    local onlySec = trimmed:match("^(%d+)s?$")
    if onlySec then
        return tonumber(onlySec) == 0
    end

    -- กรณีเกมแสดงเป็น % ครบ 100%
    local pct = trimmed:match("^(%d+)%%$")
    if pct then
        return tonumber(pct) >= 100
    end

    return false
end

----------------------------------------------------------------
-- Combat step helper: ตีมอน 1 ตัว (จนตายหรือเปลี่ยนเป้าหมาย)
-- ใช้วิธีตีแบบ Auto Farm ผ่าน Addons.ms.combatAttack (tween เข้าจุดยืนด้านที่เลือก + หันหน้า + ตีระหว่าง tween)
----------------------------------------------------------------
function Fn.engageTargetLegacy(target, myGen, maxHoldSec, targetPart)
    if not (target and Fn.isMobAlive(target)) then return false end
    local deadline = os.clock() + (maxHoldSec or 10)
    -- targetPart (optional) = จุดที่ใช้บินเข้า/หันหน้า/วัดระยะแทน modelPart(target) เช่น UpperTorsoScarf ของบอส
    local cachedPart = nil
    local function resolvePart()
        if targetPart and targetPart.Parent then return targetPart end
        -- จำ part ที่เจอไว้ กัน modelPart (ค้นหาในโมเดล) ถูกเรียกทุกเฟรม
        if cachedPart and cachedPart.Parent then return cachedPart end
        cachedPart = modelPart(target)
        return cachedPart
    end

    -- บังคับหันหน้าตัวละครเข้าหามอนทุกเฟรมระหว่างตี
    -- (เซ็ต CFrame แค่ครั้งเดียวก่อน swing เกม/local script อาจหมุนตัวกลับทิศเดิม)
    local faceConn = RunService.RenderStepped:Connect(function()
        if not Fn.isMobAlive(target) then return end
        local t = resolvePart()
        if t then faceTo(t.Position) end
    end)

    while Fn.isRunning(myGen) and Fn.isMobAlive(target) and os.clock() < deadline do
        if not Fn.isPlayerAlive() then
            break
        end
        local root = Fn.getHRP()
        local tp = resolvePart()
        if not (root and tp) then
            task.wait(0.1)
            break
        end

        local dist = (root.Position - tp.Position).Magnitude
        if dist > Config.attackDist then
            flyTo(tp.Position, Config.attackDist - 1, 8, myGen, function()
                return Fn.isMobAlive(target)
            end)
        end

        if Fn.isMobAlive(target) and Fn.isPlayerAlive() then
            local tp2 = resolvePart()
            if tp2 then
                faceTo(tp2.Position)
                Fn.attackWeapon()
                faceTo(tp2.Position)
                Fn.skillUse("Z", "SkillA", 6)
                Fn.skillUse("X", "SkillB", 10)
                faceTo(tp2.Position)
            end
        end
        task.wait(Config.swingDelay)
    end

    pcall(function() faceConn:Disconnect() end)
    return not Fn.isMobAlive(target)
end

function Fn.engageTarget(target, myGen, maxHoldSec, targetPart)
    if not (target and Fn.isMobAlive(target)) then return false end
    local ms = Addons.ms
    if ms and ms.combatAttack then
        local cachedPart = nil
        local function resolvePart()
            if targetPart and targetPart.Parent then return targetPart end
            if cachedPart and cachedPart.Parent then return cachedPart end
            cachedPart = modelPart(target)
            return cachedPart
        end
        -- บังคับปล่อย hover/tween ของ frostbound เองก่อน ให้ ms คุมตัวละคร
        cancelTween()
        ms.combatAttack(resolvePart, {
            isAlive = function() return Fn.isMobAlive(target) end,
            shouldContinue = function() return Fn.isRunning(myGen) and Fn.isPlayerAlive() end,
            timeout = maxHoldSec or 10,
        })
        return not Fn.isMobAlive(target)
    end
    return Fn.engageTargetLegacy(target, myGen, maxHoldSec, targetPart)
end

----------------------------------------------------------------
-- Step 1: ตรวจ PlaceId แล้วสร้างห้องเข้า Frostbound
----------------------------------------------------------------
function Fn.stepEnsureInDungeon(myGen)
    if Fn.inFrostboundPlace() then
        log("อยู่ใน Frostbound Workshop แล้ว (PlaceId=" .. tostring(game.PlaceId) .. ")")
        return true
    end

    local diff = math.clamp(math.floor(tonumber(Config.difficulty) or 2), 1, 2)
    local size = math.clamp(math.floor(tonumber(Config.partySize) or 1), 1, 4)

    setStatus("Auto Frostbound: กำลังสร้างห้อง...")
    while Fn.isRunning(myGen) and not Fn.inFrostboundPlace() do
        -- ลำดับเดียวกับโค้ดเก่าที่ใช้ได้ (attemptEnterFrostbound):
        -- ChooseTier -> Search -> Respond(true) -> DungeonService.Enter
        Fn.invokeRF("DungeonService", "ChooseTier", diff)
        task.wait(0.3)
        Fn.invokeRF("MatchmakingService", "Search", DUNGEON_NAME, diff, size, 0)
        task.wait(0.3)
        Fn.invokeRF("MatchmakingService", "Respond", true)
        task.wait(0.3)
        Fn.invokeRF("DungeonService", "Enter", 1)

        -- ไม่ดูค่าที่ remote คืน แต่ดูว่าวาร์ปเข้า PlaceId ของดันจริงไหม
        setStatus("Auto Frostbound: ส่งคำขอเข้าดันแล้ว รอวาร์ป...")
        local waitEnd = os.clock() + 30
        while Fn.isRunning(myGen) and not Fn.inFrostboundPlace() and os.clock() < waitEnd do
            task.wait(0.5)
        end
        if Fn.inFrostboundPlace() then
            return true
        end

        Fn.logWarn("ยังไม่เข้าดัน (PlaceId=" .. tostring(game.PlaceId) .. ") ลองใหม่ใน " .. tostring(Config.matchmakingRetrySec) .. " วิ")
        setStatus("Auto Frostbound: เข้าดันไม่สำเร็จ ลองใหม่...")
        task.wait(Config.matchmakingRetrySec)
    end
    return Fn.inFrostboundPlace()
end

----------------------------------------------------------------
-- Step 2: Escort Sleigh ตามข้อความ ContentText ใน Objectives
--   "Get close to the sleigh to move it" -> บินไปที่ Sleigh["Cube.022"]
--   "Enemies are blocking the sleigh!"   -> บินไปตีมอนที่เกิดรอบ Sleigh ให้หมด
--   "Go through the big doors"           -> จบ Stage 2 (เข้า Stage 3)
-- ลำดับใหม่: หา/ตีมอนรอบๆ ตัวก่อนทุกครั้งที่เจอ -> มอนหมดค่อยบินไปชิด Sleigh ให้ Sleigh เดิน
-- (ไม่บินตาม Sleigh ตลอดเวลาแล้วรอให้มอนมาอยู่ใกล้ Sleigh ค่อยตี)
----------------------------------------------------------------
function Fn.stepEscortSleigh(myGen)
    setStatus("Auto Frostbound [2/4]: เริ่ม escort Sleigh (ตีมอนรอบๆ ก่อน)")
    log("เริ่ม Stage 2: Escort Sleigh")

    local t0 = os.clock()
    local lastText = nil

    while Fn.isRunning(myGen) and Fn.inFrostboundPlace() and (os.clock() - t0 < Config.stageMaxSec) do
        if not Fn.waitForCharacter(myGen, 10) then
            setStatus("Auto Frostbound [2/4]: รอตัวละครเกิดใหม่...")
            task.wait(0.5)
        else
            local objText = Fn.getObjectivesText()
            local root = Fn.getHRP()
            local cubePos = Fn.getSleighCubePos()

            if objText ~= lastText then
                lastText = objText
                log(("Stage 2: ContentText = %q"):format(objText))
            end

            if Fn.isGoThroughBigDoorsText(objText) or Fn.isHoldOutText(objText) then
                -- "Go through the big doors" = Sleigh ถึงประตูแล้ว / "Hold out until the attack ends" = เข้า stage 3 แล้ว
                log(("Stage 2 จบ: ContentText = %q (%.1f วิ)"):format(objText, os.clock() - t0))
                setStatus("Auto Frostbound [2/4]: เข้า stage 3 แล้ว ไปคุ้มกันต้นคริสต์มาส")
                cancelTween()
                return true
            end

            -- 1) หามอนรอบตัว/รอบ Sleigh ก่อน -> ตีให้หมด (ใช้ sleighMobRadius = ระยะรอบจุดยืนรอ)
            local origin = (root and root.Position) or cubePos
            local mob = origin and Fn.findNearestMob(origin, Config.sleighMobRadius or 10)
            if mob then
                setStatus(("Auto Frostbound [2/4]: ตีมอนรอบๆ (%s)"):format(tostring(mob.Name)))
                Fn.engageTarget(mob, myGen, 20)
                task.wait(0.1)
            elseif cubePos and root and (root.Position - cubePos).Magnitude > 4 then
                -- 2) มอนหมดแล้ว -> บินไปชิด Sleigh (Cube.022) ให้ Sleigh เดิน
                setStatus("Auto Frostbound [2/4]: มอนหมดแล้ว บินไปที่ Sleigh (Cube.022)")
                flyTo(cubePos, 3, 25, myGen, function()
                    return Fn.isRunning(myGen) and Fn.isPlayerAlive()
                end, true)
            elseif cubePos then
                setStatus("Auto Frostbound [2/4]: อยู่ชิด Sleigh แล้ว รอ Sleigh เดิน")
                task.wait(0.2)
            else
                setStatus("Auto Frostbound [2/4]: รอ Sleigh ปรากฏ...")
                task.wait(0.25)
            end
        end
    end

    Fn.logWarn("Stage 2: หมดเวลาหรือถูกหยุดก่อนเห็น \"Go through the big doors\"")
    return false
end

----------------------------------------------------------------
-- Step 3: ป้องกัน Christmas Tree จนเวลาหมดและฆ่ามอนหมด
----------------------------------------------------------------
function Fn.stepDefendChristmasTree(myGen)
    log("เริ่ม Stage 3: Christmas Tree")
    if Fn.isGoThroughBigDoorsText(Fn.getObjectivesText()) then
        setStatus(Fn.L("frostboundStatusDoors"))
        local ok, door = pcall(function()
            return Workspace.RaidLevels["1"].Map["Stage 2"].Exterior:GetChildren()[3].Doors.Door
        end)
        local doorPart = ok and modelPart(door)
        if not doorPart then
            setStatus(Fn.L("frostboundStatusDoorWait"))
            return false
        end
        if not flyTo(doorPart.Position, 3, 25, myGen, nil, true) or not Fn.isRunning(myGen) then return false end
    end
    setStatus("Auto Frostbound [3/4]: กำลังบินไปที่ Christmas Tree")

    local treePos = Fn.getChristmasTreePos()
    if treePos then
        flyTo(treePos, 10, 25, myGen)
    end

    local t0 = os.clock()
    local sawTimerRow = false
    local lastObjText = nil
    local timerDone = false
    local clearConfirmAt = nil

    while Fn.isRunning(myGen) and Fn.inFrostboundPlace() and (os.clock() - t0 < Config.stageMaxSec) do
        if not Fn.waitForCharacter(myGen, 10) then
            setStatus("Auto Frostbound [3/4]: รอตัวละครเกิดใหม่...")
            task.wait(0.5)
        else
            local objText = Fn.getObjectivesText()
            if objText ~= lastObjText then
                lastObjText = objText
                log(("Stage 3: ContentText = %q"):format(objText))
            end
            if Fn.isGoThroughFrozenCaveText(objText) then
                -- ข้อความเปลี่ยนเป็นของ stage 4 = การป้องกันจบแล้ว
                timerDone = true
            end

            local timerText = Fn.getTreeTimerText()
            if timerText ~= nil then
                sawTimerRow = true
                if Fn.isTimerFinished(timerText) then
                    timerDone = true
                end
            elseif sawTimerRow then
                -- แถว objective ที่ 2 หายไป/Count ว่างหลังเคยเห็นตัวจับเวลา = เวลาหมด/เสร็จสิ้น
                log("Stage 3: ตัวจับเวลาหายไป/ว่างหลังเคยเห็น -> ถือว่าหมดเวลา")
                timerDone = true
            end

            -- จบ Stage 3 ต้องดูจาก timer ของต้นคริสต์มาสเท่านั้น (ไม่ใช้ EdgeArrow ซึ่งอาจขึ้นจากอย่างอื่น)
            treePos = Fn.getChristmasTreePos() or treePos
            local root = Fn.getHRP()
            local anchorPos = treePos or (root and root.Position)

            if timerDone then
                -- เวลาหมดแล้ว: เคลียร์มอนที่ยังเหลือทั้งหมดใน Living ก่อนจบ ("รอเวลาหมดและมอนตายหมด")
                local straggler = Fn.findNearestMob((root and root.Position) or anchorPos, math.huge)
                if straggler then
                    clearConfirmAt = nil
                    setStatus(("Auto Frostbound [3/4]: เวลาหมดแล้ว เคลียร์มอนที่เหลือใน Living (%s)"):format(tostring(straggler.Name)))
                    Fn.engageTarget(straggler, myGen, 20)
                    task.wait(0.15)
                elseif treePos and root and (root.Position - treePos).Magnitude > 14 then
                    setStatus("Auto Frostbound [3/4]: บินกลับไปที่ Christmas Tree")
                    flyTo(treePos, 10, 15, myGen)
                elseif not clearConfirmAt then
                    clearConfirmAt = os.clock()
                    setStatus("Auto Frostbound [3/4]: เวลาหมด รอยืนยันมอนตายหมด...")
                    task.wait(0.2)
                elseif clearConfirmAt and os.clock() - clearConfirmAt >= 2.0 then
                    log("Stage 3 เสร็จ: เวลาหมดและไม่มีมอนเหลือ")
                    return true
                else
                    task.wait(0.2)
                end
            else
                -- ยังไม่หมดเวลา: ไล่ตีมอนที่เกิดรอบต้นคริสต์มาสเรื่อยๆ
                local mob = Fn.findNearestMob(anchorPos, Config.mobSearchRadius)
                if mob then
                    setStatus(("Auto Frostbound [3/4]: ตีมอนป้องกันต้นคริสต์มาส (%s)"):format(timerText or "running"))
                    Fn.engageTarget(mob, myGen, 10)
                    -- หลังตีจบ ลูปจะเช็คมอนตัวถัดไปเอง (ถ้าหมดจะเข้า branch else แล้วบินกลับต้นคริสต์มาส)
                else
                    if treePos and root and (root.Position - treePos).Magnitude > 14 then
                        setStatus("Auto Frostbound [3/4]: บินกลับไปที่ Christmas Tree")
                        flyTo(treePos, 10, 15, myGen)
                    end
                    setStatus(("Auto Frostbound [3/4]: รอเวลาจบที่ต้นคริสต์มาส (%s)"):format(timerText or "waiting"))
                    task.wait(0.35)
                end
            end
        end
    end

    if timerDone then
        local h = Fn.getHRP()
        local origin = (h and h.Position) or Fn.getChristmasTreePos()
        if not Fn.findNearestMob(origin, math.huge) then
            return true
        end
    end
    Fn.logWarn("Stage 3: หมดเวลาหรือถูกหยุดก่อนเวลาจบ/ยังมีมอนเหลือ")
    return false
end

----------------------------------------------------------------
-- Step 4: บินไปประตูห้องบอส แล้วตีบอส Lava Golem
----------------------------------------------------------------
function Fn.stepBossFight(myGen)
    setStatus("Auto Frostbound [4/4]: กำลังไป Stage 4 (Frozen Cave)")
    local stage, objText = Fn.detectStageFromTracker()
    log(("Stage 4: tracker stage=%s ContentText=%q"):format(tostring(stage), tostring(objText)))

    -- 1) "Go through the frozen cave" = อยู่ Stage 4 -> บินไปประตู Frozen Cave ฝั่ง Right
    if Fn.isGoThroughFrozenCaveText(objText) then
        local cavePos = Fn.getFrozenCavePos()
        if cavePos then
            setStatus("Auto Frostbound [4/4]: บินไปตาม \"Go through the frozen cave\"")
            log("Stage 4: บินไปประตู Frozen Cave (Right) pos=" .. tostring(cavePos))
            flyTo(cavePos, 6, 25, myGen)
        else
            Fn.logWarn("Stage 4: เจอ \"Go through the frozen cave\" แต่หาจุดประตู Right ไม่เจอ -> ใช้ประตูเดิม")
            local door = Fn.getBossDoorPart()
            if door then
                flyTo(door.Position, 8, 25, myGen)
            end
        end
    end

    -- 2) บินไปจุดรอบอสเกิด (uneven terrain)
    local spawnPos = Fn.getBossSpawnAreaPos()
    if spawnPos then
        setStatus("Auto Frostbound [4/4]: บินไปจุดรอบอสเกิด")
        log("Stage 4: บินไปจุดรอบอสเกิด pos=" .. tostring(spawnPos))
        flyTo(spawnPos, 8, 25, myGen)
    else
        Fn.logWarn("Stage 4: หาจุดรอบอสเกิด (Stone:GetChildren()[199]) ไม่เจอ")
    end

    -- 3) รอบอส Lava Golem เกิด/โหลดเข้า Workspace.Living
    local waitBossStart = os.clock()
    local boss = nil
    while Fn.isRunning(myGen) and Fn.inFrostboundPlace() and os.clock() - waitBossStart < 45 do
        boss = Fn.findBossLavaGolem()
        if boss then break end
        if Fn.detectStageFromTracker() == 5 then
            log("Stage 4 จบ: tracker ขึ้น Workshop Save ระหว่างรอบอส")
            return true
        end
        setStatus("Auto Frostbound [4/4]: รอบอส Lava Golem ปรากฏ...")
        task.wait(0.5)
    end

    if not boss then
        Fn.logWarn("ไม่พบบอส Lava Golem ภายในเวลาที่กำหนด")
        return false
    end

    -- 4) บินเข้าตีบอสโดยใช้จุด LavaGolem.UpperTorsoScarf (บังคับหันหน้าเข้าหาบอสระหว่างตี)
    local t0 = os.clock()
    while Fn.isRunning(myGen) and Fn.inFrostboundPlace() and (os.clock() - t0 < Config.stageMaxSec) do
        if Fn.detectStageFromTracker() == 5 then
            log("Stage 4 เสร็จ: tracker ขึ้น Workshop Save")
            return true
        end
        if not Fn.waitForCharacter(myGen, 10) then
            setStatus("Auto Frostbound [4/4]: รอตัวละครเกิดใหม่...")
            task.wait(0.5)
        else
            if not Fn.isMobAlive(boss) then
                -- เช็คอีกทีเผื่อมี Lava Golem ตัวใหม่เกิดซ้ำ
                local another = Fn.findBossLavaGolem()
                if another and Fn.isMobAlive(another) then
                    boss = another
                else
                    log("Stage 4 เสร็จ: กำจัดบอส Lava Golem แล้ว")
                    return true
                end
            end

            local atkPart = Fn.getBossAttackPart(boss)
            local hum = boss:FindFirstChildOfClass("Humanoid")
            local hpText = hum and ("%d/%d"):format(math.floor(hum.Health), math.floor(hum.MaxHealth)) or "?"
            setStatus("Auto Frostbound [4/4]: กำลังตีบอส " .. tostring(boss.Name) .. " (" .. hpText .. ")")

            if atkPart then
                Fn.engageTarget(boss, myGen, 6, atkPart)
            else
                task.wait(0.2)
            end
        end
    end

    return not Fn.isMobAlive(boss)
end

----------------------------------------------------------------
-- Step 5: โหวต Retry แล้วรอรอบใหม่
----------------------------------------------------------------
function Fn.stepRetry(myGen)
    if not Config.autoRetry then
        setStatus("Auto Frostbound: จบรอบแล้ว (Auto Retry ปิดอยู่)")
        return false
    end

    setStatus("Auto Frostbound [5/5]: เห็น \"Workshop Save\" -> รอ 7 วิแล้วกด Retry")
    log(("Stage 5: auto retry in 7s (ContentText = %q)"):format(Fn.getObjectivesText()))
    local waitStart = os.clock()
    while Fn.isRunning(myGen) and os.clock() - waitStart < 7 do
        task.wait(0.2)
    end
    if not Fn.isRunning(myGen) then return false end
    -- ปล่อย hover/noclip ของ ms ก่อนโหวต Retry เกมจะได้รีเซ็ตรอบ/วาร์ปตัวละครได้โดยไม่ชนกับ CFrame ที่ค้างอยู่
    cancelTween()
    local msr = Addons.ms
    if msr and msr.cancelTween then pcall(msr.cancelTween) end
    local ok, _ = Fn.invokeRaidRetry()
    if not ok then
        task.wait(1.5)
        if Fn.isRunning(myGen) then
            Fn.invokeRaidRetry()
        end
    end

    -- รอ tracker ออกจากข้อความ Workshop Save / Sleigh % รีเซ็ตก่อนวน loop ถัดไป (ไม่นาน)
    local waitEnd = os.clock() + 10
    local reset = false
    while Fn.isRunning(myGen) and os.clock() < waitEnd do
        if not Fn.isWorkshopSaveText(Fn.getObjectivesText()) then
            reset = true
            break
        end
        local pct = Fn.getSleighPercent()
        if pct and pct < 100 then
            reset = true
            break
        end
        task.wait(0.5)
    end
    if Fn.isRunning(myGen) and not reset then
        Fn.logWarn("Stage 5: Retry แล้วแต่ tracker ยังไม่รีเซ็ตภายใน 10 วิ (วน loop ต่อ)")
    end
    -- รอรอบใหม่นิ่งก่อน (เกมกำลังสร้างแมพ/ตัวละคร/UI) กัน loop ไปตีมอน/อ่าน UI ระหว่างเกมโหลด
    local settleEnd = os.clock() + 1.5
    while Fn.isRunning(myGen) and os.clock() < settleEnd do
        task.wait(0.2)
    end
    return true
end

----------------------------------------------------------------
-- Main Standalone Loop
----------------------------------------------------------------
function Fn.runLoop(myGen)
    log("เริ่มทำงาน (diff=" .. tostring(Config.difficulty) .. ", partySize=" .. tostring(Config.partySize) .. ", autoRetry=" .. tostring(Config.autoRetry) .. ")")
    Fn.startNoclip()

    local okLoop, errLoop = pcall(function()
        while Fn.isRunning(myGen) do
            -- 1) ตรวจ PlaceId ก่อนสร้างห้อง
            if not Fn.stepEnsureInDungeon(myGen) then
                break
            end

            -- รอแมพ Stage 1 โหลด
            local mapWait = os.clock() + 30
            while Fn.isRunning(myGen) and Fn.inFrostboundPlace() and not Fn.getFrostboundMap() and os.clock() < mapWait do
                setStatus("Auto Frostbound: รอโหลด Stage 1...")
                task.wait(0.5)
            end
            if not Fn.isRunning(myGen) then break end
            if not Fn.waitForCharacter(myGen, 15) then
                task.wait(1)
                continue
            end

            -- ขับด้วย ContentText ใน tracker: อ่าน stage ปัจจุบันแล้วเรียก step ของ stage นั้น
            --   2 = Sleigh / 3 = ป้องกัน Christmas Tree / 4 = Frozen Cave + Lava Golem / 5 = Workshop Save -> Retry
            --   stage ไหนยังไม่จบ step จะคืนค่าออกมาแล้ววนเข้า stage เดิมซ้ำ
            local needRetry = false
            local lastStage, lastText = nil, nil
            while Fn.isRunning(myGen) and Fn.inFrostboundPlace() and not needRetry do
                local stage, objText = Fn.detectStageFromTracker()
                if stage ~= lastStage or objText ~= lastText then
                    lastStage, lastText = stage, objText
                    log(("Tracker: stage=%s ContentText=%q"):format(tostring(stage), tostring(objText)))
                end

                if stage == 5 then
                    -- "Workshop Save..." = จบบอสแล้ว -> auto retry แล้ววน loop ใหม่ทันที
                    needRetry = Fn.stepRetry(myGen)
                    if not needRetry then
                        return -- Auto Retry ปิดอยู่: จบการทำงาน
                    end
                elseif stage == 4 then
                    Fn.stepBossFight(myGen)
                    task.wait(0.3)
                elseif stage == 3 then
                    Fn.stepDefendChristmasTree(myGen)
                    task.wait(0.3)
                elseif stage == 2 then
                    Fn.stepEscortSleigh(myGen)
                    task.wait(0.3)
                elseif stage == 1 then
                    setStatus("Auto Frostbound: รอข้อความ Objective ใน tracker...")
                    task.wait(0.5)
                else
                    -- มีข้อความแต่ไม่ตรงกับ stage ที่รู้จัก -> รอ tracker เปลี่ยน
                    setStatus("Auto Frostbound: รอ tracker (ข้อความไม่รู้จัก)...")
                    task.wait(0.5)
                end
            end
            if not Fn.isRunning(myGen) then break end
            -- needRetry = true -> วนกลับไปเริ่มรอบใหม่ด้านบน (ตรวจ PlaceId/รอแมพ/อ่าน tracker ใหม่)
            -- ถ้าออกจาก loop เพราะหลุดดันเจี้ยน -> วนกลับไปสร้างห้องใหม่ด้านบนเหมือนกัน
        end
    end)

    if not okLoop then
        Fn.logWarn("Main loop error: " .. tostring(errLoop))
    end

    if myGen == runGen then
        Config.enabled = false -- loop จบเอง/error: ปลดสถานะ enabled เพื่อให้กด Start ใหม่ได้และปุ่มไม่ค้าง On
        cancelTween()
        Fn.stopNoclip()
        setStatus("Stopped")
        local ms = Addons.ms
        if ms and ms.refreshUI then pcall(ms.refreshUI) end
    end
end

----------------------------------------------------------------
-- Public Controller API (แยกขาดจาก main farm / Addons.raid)
----------------------------------------------------------------
local AutoFrostbound = {}

function AutoFrostbound.start()
    if Config.enabled then
        log("กำลังทำงานอยู่แล้ว (gen=" .. tostring(runGen) .. ")")
        return
    end
    Config.enabled = true
    runGen = runGen + 1
    local myGen = runGen
    log("Toggle ON -> start loop (PlaceId=" .. tostring(game.PlaceId) .. ", diff=" .. tostring(Config.difficulty) .. ", partySize=" .. tostring(Config.partySize) .. ")")
    setStatus("Auto Frostbound: Starting...")
    local ms = Addons.ms
    if ms and ms.refreshUI then pcall(ms.refreshUI) end
    task.spawn(function()
        if not Boot.waitReady() then
            -- ระบบหลักยังไม่พร้อม: คืนสวิตช์เป็นปิด ไม่งั้นหน้าจอโชว์เปิดค้างแต่ลูปไม่เริ่ม
            if runGen == myGen then
                Config.enabled = false
                setStatus("Stopped")
                local ms2 = Addons.ms
                if ms2 and ms2.refreshUI then pcall(ms2.refreshUI) end
            end
            return
        end
        task.wait(0.05)
        Fn.runLoop(myGen)
    end)
end

function AutoFrostbound.stop()
    Config.enabled = false
    runGen = runGen + 1
    cancelTween()
    -- ยกเลิก tween กลางของ The Forge ด้วย ไม่งั้นตัวละครค้างบินต่อหลังปิดสวิตช์
    local ms0 = Addons.ms
    if ms0 and ms0.cancelTween then pcall(ms0.cancelTween) end
    Fn.stopNoclip()
    setStatus("Stopped")
    log("หยุดทำงาน")
    local ms = Addons.ms
    if ms and ms.refreshUI then pcall(ms.refreshUI) end
end

function AutoFrostbound.setEnabled(v)
    if v then
        AutoFrostbound.start()
    else
        AutoFrostbound.stop()
    end
end

function AutoFrostbound.isEnabled()
    return Config.enabled == true
end

function AutoFrostbound.setDifficulty(v)
    local n = math.floor(tonumber(v) or 2)
    Config.difficulty = math.clamp(n, 1, 2)
    log("difficulty = " .. tostring(Config.difficulty))
end

function AutoFrostbound.setPartySize(v)
    local n = math.floor(tonumber(v) or 1)
    Config.partySize = math.clamp(n, 1, 4)
    log("partySize = " .. tostring(Config.partySize))
end

function AutoFrostbound.setSleighMobRadius(v)
    local n = math.floor(tonumber(v) or 10)
    Config.sleighMobRadius = math.clamp(n, 1, 10)
    log("sleighMobRadius = " .. tostring(Config.sleighMobRadius))
end

function AutoFrostbound.getSleighMobRadius()
    return Config.sleighMobRadius
end

function AutoFrostbound.setAutoRetry(v)
    Config.autoRetry = (v == true)
    log("autoRetry = " .. tostring(Config.autoRetry))
end

function AutoFrostbound.getDifficulty()
    return Config.difficulty
end

function AutoFrostbound.getPartySize()
    return Config.partySize
end

function AutoFrostbound.getAutoRetry()
    return Config.autoRetry == true
end

function AutoFrostbound.setOnStatus(fn)
    Config.onStatus = (type(fn) == "function") and fn or nil
end

function AutoFrostbound.getStatus()
    return currentStatus
end

function AutoFrostbound.destroy()
    alive = false
    AutoFrostbound.stop()
    if charConn then
        pcall(function() charConn:Disconnect() end)
        charConn = nil
    end
end

-- ผูก CharacterAdded เพื่อล้าง tween เก่าเมื่อตัวละคร respawn
if lp then
    charConn = lp.CharacterAdded:Connect(function()
        charGen = charGen + 1
        cancelTween()
    end)
end

-- เก็บไว้เป็น global เสริม (เรียกใช้งานจาก UI หรือ Console ได้ทันที)
_G.AutoFrostbound = AutoFrostbound
return AutoFrostbound

end)()

Addons.noclip = {
    setEnabled = function(enabled) Addons.collision.setEnabled("manual", enabled) end,
    isEnabled = function() return Addons.collision.isEnabled("manual") end,
    stop = function() Addons.collision.setEnabled("manual", false) end,
}

-- Dedicated Auto Frostbound Tab (แยกออกจาก Combat/Raid และอยู่ใน do..end กันเกินลิมิต 200 locals)
do
local fbLeft = uiRefs.tabFrostbound:Section({ Side = "Left", SubTab = Fn.L("tabFrostbound") })
fbLeft:Header({ Name = "Frostbound Workshop" })

local fbStatusPara = fbLeft:Paragraph({
    Header = "สถานะการทำงาน",
    Body = (Addons.frostbound and Addons.frostbound.getStatus and Addons.frostbound.getStatus()) or "Idle",
})

if Addons.frostbound and Addons.frostbound.setOnStatus then
    Addons.frostbound.setOnStatus(function(text)
        pcall(function()
            if fbStatusPara and fbStatusPara.UpdateBody then
                fbStatusPara:UpdateBody(tostring(text or "Idle"))
            end
        end)
    end)
end

local frostboundToggle = Fn.makeToggle(fbLeft, "cardFrostbound", (Addons.frostbound and Addons.frostbound.isEnabled and Addons.frostbound.isEnabled()) or false, function(value)
    CFG.autoFrostbound = value and true or false
    if Addons.frostbound and Addons.frostbound.setEnabled then pcall(Addons.frostbound.setEnabled, value) end
    saveConfig()
end)
uiRefs.autoFrostbound = frostboundToggle

Fn.addDesc(fbLeft, "cardFrostboundRetry", "cardFrostboundRetryDesc")
local frostboundRetryToggle = Fn.makeToggle(fbLeft, "cardFrostboundRetry", (Addons.frostbound and Addons.frostbound.getAutoRetry and Addons.frostbound.getAutoRetry()) == true, function(value)
    CFG.frostboundAutoRetry = value and true or false
    if Addons.frostbound and Addons.frostbound.setAutoRetry then pcall(Addons.frostbound.setAutoRetry, value) end
    saveConfig()
end)
uiRefs.autoFrostboundRetry = frostboundRetryToggle

local fbRight = uiRefs.tabFrostbound:Section({ Side = "Right", SubTab = Fn.L("tabFrostbound") })
fbRight:Header({ Name = "ตั้งค่าดันเจี้ยน" })

local FROSTBOUND_DIFF_OPTIONS = { "Normal (1)", "Hard (2)" }
local frostboundDiffDrop = fbRight:Dropdown({
    Name = "ความยาก (Normal / Hard)",
    Search = false,
    Multi = false,
    Required = true,
    Callback = function(value)
        local d = (tostring(value):find("1", 1, true) ~= nil) and 1 or 2
        CFG.frostboundDifficulty = d
        if Addons.frostbound and Addons.frostbound.setDifficulty then pcall(Addons.frostbound.setDifficulty, d) end
        saveConfig()
    end,
})
frostboundDiffDrop:ClearOptions()
frostboundDiffDrop:InsertOptions(FROSTBOUND_DIFF_OPTIONS)
frostboundDiffDrop:UpdateSelection((CFG.frostboundDifficulty == 1) and "Normal (1)" or "Hard (2)")
uiRefs.frostboundDifficulty = frostboundDiffDrop

local frostboundPartyInput
frostboundPartyInput = fbRight:Input({
    Name = "จำนวนคนเข้าดันเจี้ยน (1-4)",
    Placeholder = "1",
    Default = tostring(CFG.frostboundPartySize or 1),
    AcceptedCharacters = function(v) return (tostring(v):gsub("%D", "")) end,
    Callback = function(value)
        if uiSyncing then return end
        local n = math.clamp(math.floor(tonumber(value) or 1), 1, 4)
        CFG.frostboundPartySize = n
        if Addons.frostbound and Addons.frostbound.setPartySize then pcall(Addons.frostbound.setPartySize, n) end
        saveConfig()
        local fixed = tostring(n)
        if tostring(value) ~= fixed and frostboundPartyInput then frostboundPartyInput:UpdateText(fixed, true) end
    end,
})
uiRefs.frostboundPartySize = frostboundPartyInput

local frostboundSleighRadiusInput
frostboundSleighRadiusInput = fbRight:Input({
    Name = "ระยะเช็คมอนรอบ Sleigh (1-10 stud)",
    Placeholder = "10",
    Default = tostring(CFG.frostboundSleighRadius or 10),
    AcceptedCharacters = function(v) return (tostring(v):gsub("%D", "")) end,
    Callback = function(value)
        if uiSyncing then return end
        local n = math.clamp(math.floor(tonumber(value) or 10), 1, 10)
        CFG.frostboundSleighRadius = n
        if Addons.frostbound and Addons.frostbound.setSleighMobRadius then pcall(Addons.frostbound.setSleighMobRadius, n) end
        saveConfig()
        local fixed = tostring(n)
        if tostring(value) ~= fixed and frostboundSleighRadiusInput then frostboundSleighRadiusInput:UpdateText(fixed, true) end
    end,
})
uiRefs.frostboundSleighRadius = frostboundSleighRadiusInput

-- โหลดค่า config เข้าสู่ Addons.frostbound ทันที
if Addons.frostbound then
    if Addons.frostbound.setDifficulty then pcall(Addons.frostbound.setDifficulty, CFG.frostboundDifficulty or 2) end
    if Addons.frostbound.setPartySize then pcall(Addons.frostbound.setPartySize, CFG.frostboundPartySize or 1) end
    if Addons.frostbound.setSleighMobRadius then pcall(Addons.frostbound.setSleighMobRadius, CFG.frostboundSleighRadius or 10) end
end

end
Boot.advance(70)

addR = tabRaid:Section({ Side = "Left", SubTab = "Raid" })
local hdrRaid = addR:Header({ Name = Fn.L("grpRaid") })
Fn.addLoc(hdrRaid, "Header", "grpRaid")

Fn.addDesc(addR, "cardRaid", "cardRaidDesc")
local raidToggle = Fn.makeToggle(addR, "cardRaid", CFG.autoRaid, function(value)
    CFG.autoRaid = value
    if value then CFG.autoAbyss = false; syncToggle(uiRefs.autoAbyss, false) end
    if Addons.raid and Addons.raid.setRaidEnabled then pcall(Addons.raid.setRaidEnabled, value)
    elseif Addons.raid and Addons.raid.setEnabled then pcall(Addons.raid.setEnabled, value) end
    saveConfig()
end)
uiRefs.autoRaid = raidToggle

Fn.addDesc(addR, "cardRaidDelay", "cardRaidDelayDesc")
local raidDelayInput = Fn.makeNumberInput(addR, "cardRaidDelay", CFG.raidDelay, 3, 120, function(v)
    CFG.raidDelay = v
    if Addons.raid and Addons.raid.setDelay then pcall(Addons.raid.setDelay, v) end
end)
uiRefs.raidDelay = raidDelayInput

Fn.addDesc(addR, "cardRaidMax", "cardRaidMaxDesc")
local raidMaxInput = Fn.makeNumberInput(addR, "cardRaidMax", CFG.raidMaxSec, 30, 1800, function(v)
    CFG.raidMaxSec = v
    if Addons.raid and Addons.raid.setMaxSec then pcall(Addons.raid.setMaxSec, v) end
end)
uiRefs.raidMaxSec = raidMaxInput

Fn.addDesc(addR, "cardRaidDiff", "cardRaidDiffDesc")
local raidDiffInput = Fn.makeNumberInput(addR, "cardRaidDiff", CFG.raidDiff, 1, 5, function(v)
    CFG.raidDiff = v
    if Addons.raid and Addons.raid.setRaidDiff then pcall(Addons.raid.setRaidDiff, v) end
end)
uiRefs.raidDiff = raidDiffInput

Fn.addDesc(addR, "cardRaidSize", "cardRaidSizeDesc")
local raidSizeInput = Fn.makeNumberInput(addR, "cardRaidSize", CFG.raidSize, 1, 4, function(v)
    CFG.raidSize = v
    if Addons.raid and Addons.raid.setRaidSize then pcall(Addons.raid.setRaidSize, v) end
end)
uiRefs.raidSize = raidSizeInput

Fn.addDesc(addR, "cardRaidRevive", "cardRaidReviveDesc")
local raidReviveToggle = Fn.makeToggle(addR, "cardRaidRevive", CFG.raidAutoRevive, function(value)
    CFG.raidAutoRevive = value
    if Addons.raid and Addons.raid.setRevive then pcall(Addons.raid.setRevive, value) end
    saveConfig()
end)
uiRefs.raidAutoRevive = raidReviveToggle

Fn.addDesc(addR, "cardRaidVote", "cardRaidVoteDesc")
local raidVoteToggle = Fn.makeToggle(addR, "cardRaidVote", CFG.raidAutoVote, function(value)
    CFG.raidAutoVote = value
    if Addons.raid and Addons.raid.setVote then pcall(Addons.raid.setVote, value) end
    saveConfig()
end)
uiRefs.raidAutoVote = raidVoteToggle

Fn.addDesc(addR, "cardRaidSkipCutscene", "cardRaidSkipCutsceneDesc")
local raidSkipToggle = Fn.makeToggle(addR, "cardRaidSkipCutscene", CFG.raidSkipCutscene, function(value)
    CFG.raidSkipCutscene = value
    if Addons.raid and Addons.raid.setSkipCutscene then pcall(Addons.raid.setSkipCutscene, value) end
    saveConfig()
end)
uiRefs.raidSkipCutscene = raidSkipToggle

local raidLeaveBtn = addR:Button({
    Name = Fn.L("cardRaidLeave"),
    Callback = function()
        if Addons.raid and Addons.raid.leave then
            local ok, err = Addons.raid.leave()
            print("[AutoRaid] leave ok=" .. tostring(ok) .. " " .. tostring(err))
        end
    end,
})
Fn.addLoc(raidLeaveBtn, "Button", "cardRaidLeave")

-- Auto Boss (ย้ายมารวมกับ Raid / Tower of Hell)
local hdrBoss = addR:Header({ Name = Fn.L("grpBoss") })
Fn.addLoc(hdrBoss, "Header", "grpBoss")

Fn.addDesc(addR, "cardBossTarget", "cardBossTargetDesc")
-- แปลงชื่อที่แสดงใน dropdown กับชื่อบอสจริงในเกม (ใช้ตอนซิงก์ UI)
function Fn.bossNameFromLabel(value)
    if value == Fn.L("bossTargetGolem") then return "Golem" end
    if value == Fn.L("bossTargetAsura") then return "Asura's Incarnate" end
    return "Skeleton King"
end
local bossTargetDrop = Fn.makeMulti(addR, "cardBossTarget", "boss")
uiRefs.bossTarget = bossTargetDrop

Fn.addDesc(addR, "cardBossTravel", "cardBossTravelDesc")
local bossTravelDrop = Fn.makeSingle(addR, "cardBossTravel", function(value)
    local mode = (value == Fn.L("bossTravelTween")) and "tween" or "waypoint"
    CFG.bossTravelMode = mode
    if Addons.boss and Addons.boss.setTravelMode then pcall(Addons.boss.setTravelMode, mode) end
    saveConfig()
end)
uiRefs.bossTravelDrop = bossTravelDrop

Fn.addDesc(addR, "cardBoss", "cardBossDesc")
local bossToggle = Fn.makeToggle(addR, "cardBoss", CFG.autoBoss, function(value)
    CFG.autoBoss = value
    if Addons.boss and Addons.boss.setEnabled then pcall(Addons.boss.setEnabled, CFG.autoBoss) end
    saveConfig()
end)
uiRefs.autoBoss = bossToggle

Fn.addDesc(addR, "cardBossTier", "cardBossTierDesc")
local bossTierSkInput = Fn.makeNumberInput(addR, "cardBossTierSkeleton", CFG.bossTier, 1, 4, function(v)
    CFG.bossTier = v
    if Addons.boss and Addons.boss.setTierFor then pcall(Addons.boss.setTierFor, "Skeleton King", v) end
end)
uiRefs.bossTierSk = bossTierSkInput
local bossTierGolemInput = Fn.makeNumberInput(addR, "cardBossTierGolem", 1, 1, 4, function(v)
    if Addons.boss and Addons.boss.setTierFor then pcall(Addons.boss.setTierFor, "Golem", v) end
end)
uiRefs.bossTierGolem = bossTierGolemInput
local bossTierAsuraInput = Fn.makeNumberInput(addR, "cardBossTierAsura", 3, 1, 4, function(v)
    if Addons.boss and Addons.boss.setTierFor then pcall(Addons.boss.setTierFor, "Asura's Incarnate", v) end
end)
uiRefs.bossTierAsura = bossTierAsuraInput

Fn.addDesc(addR, "cardBossCd", "cardBossCdDesc")
local bossCdInput = Fn.makeNumberInput(addR, "cardBossCd", CFG.bossCooldown, 600, 3600, function(v)
    CFG.bossCooldown = v
    if Addons.boss and Addons.boss.setCooldownWait then pcall(Addons.boss.setCooldownWait, CFG.bossCooldown) end
end)
uiRefs.bossCooldown = bossCdInput

addR = tabMisc:Section({ Side = "Left", SubTab = "Extras" })
local hdrExtras = addR:Header({ Name = Fn.L("grpExtras") })
Fn.addLoc(hdrExtras, "Header", "grpExtras")

local extrasMore = {
    { ui = "autoExMastery", card = "cardExMastery", desc = "cardExMasteryDesc", cfg = "autoExMastery", setter = "setMastery" },
    { ui = "autoExGuild", card = "cardExGuild", desc = "cardExGuildDesc", cfg = "autoExGuild", setter = "setGuild" },
    { ui = "autoExEventChest", card = "cardExEventChest", desc = "cardExEventChestDesc", cfg = "autoExEventChest", setter = "setEventChest" },
    { ui = "autoExRestartWarn", card = "cardExRestartWarn", desc = "cardExRestartWarnDesc", cfg = "autoExRestartWarn", setter = "setRestartWarn" },
}
for _, c in ipairs(extrasMore) do
    Fn.addDesc(addR, c.card, c.desc)
    local t = Fn.makeToggle(addR, c.card, CFG[c.cfg], function(value)
        CFG[c.cfg] = value
        if Addons.extras and Addons.extras[c.setter] then pcall(Addons.extras[c.setter], value) end
        saveConfig()
    end)
    uiRefs[c.ui] = t
end

Fn.addDesc(addR, "cardExInterval", "cardExIntervalDesc")
local extrasIntervalInput = Fn.makeNumberInput(addR, "cardExInterval", CFG.autoExInterval, 15, 600, function(v)
    CFG.autoExInterval = v
    if Addons.extras and Addons.extras.setInterval then pcall(Addons.extras.setInterval, v) end
end)
uiRefs.extrasInterval = extrasIntervalInput

-- สแกน remote ในแผนที่ (อ่านอย่างเดียว ไม่เรียก ไม่ hook)
do
    Fn.addDesc(addR, "cardExScan", "cardExScanDesc")
    local scanStatus = addR:Label({ Text = Fn.L("scanIdle") })
    local scanStatusLoc = { obj = scanStatus, kind = "Label", key = "scanIdle" }
    uiRefs.loc[#uiRefs.loc + 1] = scanStatusLoc
    local function setScanStatus(key)
        scanStatusLoc.key = key
        scanStatus:UpdateName(Fn.L(key))
    end
    local lastScanText = nil
    -- คืนข้อความรายงาน, จำนวนรวม, จำนวน Knit (nil = อ่านไม่ได้)
    local function buildRemoteScanReport()
        local all
        local ok = pcall(function() all = RS:GetDescendants() end)
        if not ok or type(all) ~= "table" then return nil end
        local knit, other, total, knitCount = {}, {}, 0, 0
        for _, d in ipairs(all) do
            local cls = d.ClassName
            if cls == "RemoteFunction" or cls == "RemoteEvent" or cls == "UnreliableRemoteEvent" then
                total = total + 1
                local full = d:GetFullName()
                local svc, kind, rname = full:match("Packages%.Knit%.Services%.([^%.]+)%.([^%.]+)%.([^%.]+)$")
                if svc and kind then
                    knitCount = knitCount + 1
                    local gk = svc .. "." .. kind
                    local g = knit[gk]
                    if not g then g = {}; knit[gk] = g end
                    g[#g + 1] = rname
                else
                    other[#other + 1] = full .. " [" .. cls .. "]"
                end
            end
        end
        local lines = {}
        lines[#lines + 1] = Fn.L("scanRepHead"):format(total, knitCount, total - knitCount)
        lines[#lines + 1] = Fn.L("scanRepKnit")
        local keys = {}
        for gk in pairs(knit) do keys[#keys + 1] = gk end
        table.sort(keys)
        for _, gk in ipairs(keys) do
            local names = knit[gk]
            table.sort(names)
            lines[#lines + 1] = "  " .. gk .. ": " .. table.concat(names, ", ")
        end
        if #other > 0 then
            table.sort(other)
            lines[#lines + 1] = Fn.L("scanRepOther")
            for _, line in ipairs(other) do
                lines[#lines + 1] = "  " .. line
            end
        end
        return table.concat(lines, "\n"), total, knitCount
    end
    local scanNowBtn = addR:Button({
        Name = Fn.L("cardExScanNow"),
        Callback = function()
            local text, total, knitCount = buildRemoteScanReport()
            if not text then
                setScanStatus("scanFailed")
                return
            end
            lastScanText = text
            setScanStatus("scanFound")
            for line in string.gmatch(text, "[^\n]+") do
                print("[ForgeMS][Scan] " .. line)
            end
            Fn.logToFile("[Scan] remotes=" .. tostring(total) .. " knit=" .. tostring(knitCount) .. " other=" .. tostring(total - knitCount))
        end,
    })
    Fn.addLoc(scanNowBtn, "Button", "cardExScanNow")
    local scanCopyBtn = addR:Button({
        Name = Fn.L("cardExScanCopy"),
        Callback = function()
            if not lastScanText then
                setScanStatus("scanCopyEmpty")
                return
            end
            if typeof(setclipboard) ~= "function" then
                setScanStatus("scanCopyNoApi")
                return
            end
            local ok = pcall(setclipboard, lastScanText)
            setScanStatus(ok and "scanCopyDone" or "scanCopyNoApi")
        end,
    })
    Fn.addLoc(scanCopyBtn, "Button", "cardExScanCopy")
end

-- ตรวจของสำคัญในแผนที่ตอนเปิด (อ่านอย่างเดียว ไม่ปิดหรือแก้ค่าอะไรเอง)
do
    Fn.addDesc(addR, "cardExCheck", "cardExCheckDesc")
    local mapCheckLabel = addR:Label({ Text = Fn.L("checkRunning") })
    local mapCheckState = { missing = nil, failed = false }
    local function renderMapCheck()
        if not alive or unloading then return end
        if mapCheckState.failed then
            mapCheckLabel:UpdateName(Fn.L("checkFailed"))
            return
        end
        local missing = mapCheckState.missing
        if not missing then
            mapCheckLabel:UpdateName(Fn.L("checkRunning"))
            return
        end
        if #missing == 0 then
            mapCheckLabel:UpdateName(Fn.L("checkAllOk"))
            return
        end
        local lines = { Fn.L("checkMissingHead"):format(#missing) }
        for _, item in ipairs(missing) do
            lines[#lines + 1] = Fn.L("checkLine"):format(item.name, Fn.L(item.feat))
        end
        mapCheckLabel:UpdateName(table.concat(lines, "\n"))
    end
    uiRefs.mapCheckRender = renderMapCheck

    local function findWsPath(path)
        local node = workspace
        for part in string.gmatch(path, "[^%.]+") do
            if not node then return nil end
            node = node:FindFirstChild(part)
        end
        return node
    end

    local function runMapCheck()
        local missing = {}
        local function addMiss(name, feat)
            missing[#missing + 1] = { name = name, feat = feat }
        end
        -- remote หลักที่เอกสารของเกมยืนยัน (เจอครบทุกแมพในไฟล์ dump)
        local remotes = {
            { "ToolService", "ToolActivated", "checkFeatIsland" },
            { "ServerBrowserService", "GetServers", "checkFeatIsland" },
            { "PortalService", "TeleportToIsland", "checkFeatIsland" },
            { "WaypointService", "RequestTeleport", "checkFeatWaypoint" },
            { "PartyService", "CreateParty", "checkFeatBoss" },
            { "PartyService", "SetTier", "checkFeatBoss" },
            { "PartyService", "Activate", "checkFeatBoss" },
            { "MatchmakingService", "Search", "checkFeatRaid" },
            { "RaidService", "GoToIsland", "checkFeatRaid" },
            { "AbyssService", "Enter", "checkFeatRaidAbyss" },
            { "AbyssService", "Leave", "checkFeatRaidAbyss" },
        }
        for _, r in ipairs(remotes) do
            local label = r[1] .. ".RF." .. r[2]
            local checkOk, found = pcall(Fn.getRemote, r[1], r[2])
            if (not checkOk) or (not found) then addMiss(label, r[3]) end
        end

        local pid = game.PlaceId
        local ISLAND1, ISLAND2, ISLAND3, ISLAND4 = 76558904092080, 129009554587176, 131884594917121, 74414241680540
        local RAID_PID = 84980181568016
        -- ชื่อจุดวาร์ปใน Workspace.Waypoints ของแต่ละเกาะ (จากไฟล์ dump แผนที่)
        local MAP_WAYPOINTS = {
            [ISLAND2] = { "Village", "RuinedCave", "Goblin King" },
            [ISLAND3] = { "Ferry", "Village", "Spider Cave", "The Peak" },
            [ISLAND4] = { "Holy Tree", "Raids", "Bamboo Cave", "Asura's Temple", "Town Hall", "Shogun's Island" },
        }
        -- จุดสร้างห้องบอสที่ Auto Boss ใช้ (Workspace.Proximity...)
        local MAP_GATES = {
            [ISLAND2] = { base = "Proximity.CreatePartySkeleton" },
            [ISLAND3] = { base = "Proximity.CreateParty", child = "Golem" },
            [ISLAND4] = { base = "Proximity.CreateParty", child = "Asura's Incarnate" },
        }
        if pid == ISLAND1 or pid == ISLAND2 or pid == ISLAND3 or pid == ISLAND4 then
            if not findWsPath("Forges") then addMiss("Workspace.Forges", "checkFeatMining") end
        end
        local pads = MAP_WAYPOINTS[pid]
        if pads then
            local wp = findWsPath("Waypoints")
            if not wp then
                addMiss("Workspace.Waypoints", "checkFeatWaypoint")
            else
                for _, name in ipairs(pads) do
                    if not wp:FindFirstChild(name) then
                        addMiss("Workspace.Waypoints." .. name, "checkFeatWaypoint")
                    end
                end
            end
        end
        local gate = MAP_GATES[pid]
        if gate then
            local g = findWsPath(gate.base)
            if not g then
                addMiss("Workspace." .. gate.base, "checkFeatBoss")
            elseif gate.child and not g:FindFirstChild(gate.child) then
                addMiss("Workspace." .. gate.base .. "." .. gate.child, "checkFeatBoss")
            end
        end
        if pid == RAID_PID then
            if not (findWsPath("RaidLevels") or findWsPath("OldRaidLevel")) then
                addMiss("Workspace.RaidLevels / OldRaidLevel", "checkFeatRaid")
            end
            if not findWsPath("AbyssArenas") then
                addMiss("Workspace.AbyssArenas", "checkFeatRaidAbyss")
            end
        end

        mapCheckState.missing = missing
        mapCheckState.failed = false
        renderMapCheck()
        if #missing == 0 then
            print("[ForgeMS][Check] map check ok (PlaceId=" .. tostring(pid) .. ")")
        else
            print("[ForgeMS][Check] missing " .. #missing .. " items (PlaceId=" .. tostring(pid) .. ")")
            local names = {}
            for _, item in ipairs(missing) do
                print("[ForgeMS][Check] - missing " .. item.name .. " (" .. item.feat .. ")")
                names[#names + 1] = item.name
            end
            Fn.logToFile("[Check] missing=" .. #missing .. ": " .. table.concat(names, ", "))
        end
    end

    task.defer(function()
        if unloading then return end
        local ok, err = pcall(runMapCheck)
        if not ok then
            mapCheckState.failed = true
            pcall(renderMapCheck)
            print("[ForgeMS][Check] error: " .. tostring(err))
        end
    end)
end

-- Forge & Gear: Craft
addR = tabForge:Section({ Side = "Left", SubTab = "Craft" })
local hdrCraft = addR:Header({ Name = "CRAFT" })
Fn.addDesc(addR, "cardExCraft", "cardExCraftDesc")
local exCraftToggle = Fn.makeToggle(addR, "cardExCraft", CFG.autoExCraft, function(value)
    CFG.autoExCraft = value
    if Addons.extras and Addons.extras.setCraft then pcall(Addons.extras.setCraft, value) end
    saveConfig()
end)
uiRefs.autoExCraft = exCraftToggle
local craftNowBtn = addR:Button({
    Name = Fn.L("cardCraftNow"),
    Callback = function()
        if Addons.extras and Addons.extras.claimCraftNow then
            local ok, msg = Addons.extras.claimCraftNow()
            print("[AutoExtras] craftNow ok=" .. tostring(ok) .. " " .. tostring(msg))
        end
    end,
})
Fn.addLoc(craftNowBtn, "Button", "cardCraftNow")

-- Forge & Gear: Runes
addR = tabForge:Section({ Side = "Left", SubTab = "Runes" })
local hdrRunes = addR:Header({ Name = "RUNES" })
Fn.addDesc(addR, "cardExRunes", "cardExRunesDesc")
local exRunesToggle = Fn.makeToggle(addR, "cardExRunes", CFG.autoExRunes, function(value)
    CFG.autoExRunes = value
    if Addons.extras and Addons.extras.setRunes then pcall(Addons.extras.setRunes, value) end
    saveConfig()
end)
uiRefs.autoExRunes = exRunesToggle
local runesNowBtn = addR:Button({
    Name = Fn.L("cardRunesNow"),
    Callback = function()
        if Addons.extras and Addons.extras.runesNow then
            local ok, msg = Addons.extras.runesNow()
            print("[AutoExtras] runesNow ok=" .. tostring(ok) .. " " .. tostring(msg))
        end
    end,
})
Fn.addLoc(runesNowBtn, "Button", "cardRunesNow")

-- Forge & Gear: Enhancer
addR = tabForge:Section({ Side = "Left", SubTab = "Enhancer" })
local hdrEnh = addR:Header({ Name = "ENHANCER" })
Fn.addDesc(addR, "cardExEnhance", "cardExEnhanceDesc")
local exEnhanceToggle = Fn.makeToggle(addR, "cardExEnhance", CFG.autoExEnhance, function(value)
    CFG.autoExEnhance = value
    if Addons.extras and Addons.extras.setEnhance then pcall(Addons.extras.setEnhance, value) end
    saveConfig()
end)
uiRefs.autoExEnhance = exEnhanceToggle
Fn.addDesc(addR, "cardExEnhanceMin", "cardExEnhanceMinDesc")
local exEnhanceMinInput = Fn.makeNumberInput(addR, "cardExEnhanceMin", math.floor((tonumber(CFG.autoExEnhanceMinChance) or 0.5) * 100), 5, 100, function(v)
    CFG.autoExEnhanceMinChance = v / 100
    if Addons.extras and Addons.extras.setEnhanceMinChance then pcall(Addons.extras.setEnhanceMinChance, CFG.autoExEnhanceMinChance) end
end)
uiRefs.autoExEnhanceMin = exEnhanceMinInput
Fn.addDesc(addR, "cardExSeal", "cardExSealDesc")
local exSealToggle = Fn.makeToggle(addR, "cardExSeal", CFG.autoExSeal, function(value)
    CFG.autoExSeal = value
    if Addons.extras and Addons.extras.setSealFailStack then pcall(Addons.extras.setSealFailStack, value) end
    saveConfig()
end)
uiRefs.autoExSeal = exSealToggle
local enhanceNowBtn = addR:Button({
    Name = Fn.L("cardEnhanceNow"),
    Callback = function()
        if Addons.extras and Addons.extras.enhanceNow then
            local ok, msg = Addons.extras.enhanceNow()
            print("[AutoExtras] enhanceNow ok=" .. tostring(ok) .. " " .. tostring(msg))
        end
    end,
})
Fn.addLoc(enhanceNowBtn, "Button", "cardEnhanceNow")

-- Forge & Gear: Accessories
addR = tabForge:Section({ Side = "Left", SubTab = "Accessories" })
local hdrAcc = addR:Header({ Name = "ACCESSORIES" })
Fn.addDesc(addR, "cardExAccessory", "cardExAccessoryDesc")
local exAccessoryToggle = Fn.makeToggle(addR, "cardExAccessory", CFG.autoExAccessory, function(value)
    CFG.autoExAccessory = value
    if Addons.extras and Addons.extras.setAccessory then pcall(Addons.extras.setAccessory, value) end
    saveConfig()
end)
uiRefs.autoExAccessory = exAccessoryToggle

-- Combat: Abyss
addR = tabRaid:Section({ Side = "Left", SubTab = "Abyss" })
local hdrAbyss = addR:Header({ Name = "ABYSS" })
Fn.addDesc(addR, "cardAbyss", "cardAbyssDesc")
local abyssAutoToggle = Fn.makeToggle(addR, "cardAbyss", CFG.autoAbyss, function(value)
    CFG.autoAbyss = value
    if value then CFG.autoRaid = false; syncToggle(uiRefs.autoRaid, false) end
    if Addons.raid and Addons.raid.setAbyssEnabled then pcall(Addons.raid.setAbyssEnabled, value) end
    saveConfig()
end)
uiRefs.autoAbyss = abyssAutoToggle
Fn.addDesc(addR, "cardAbyssPick", "cardAbyssPickDesc")
local abyssPickToggle = Fn.makeToggle(addR, "cardAbyssPick", CFG.raidAbyssPick, function(value)
    CFG.raidAbyssPick = value
    if Addons.raid and Addons.raid.setAbyssPick then pcall(Addons.raid.setAbyssPick, value) end
    saveConfig()
end)
uiRefs.raidAbyssPick = abyssPickToggle
Fn.addDesc(addR, "cardAbyssReroll", "cardAbyssRerollDesc")
local abyssRerollToggle = Fn.makeToggle(addR, "cardAbyssReroll", CFG.raidAbyssReroll, function(value)
    CFG.raidAbyssReroll = value
    if Addons.raid and Addons.raid.setAbyssReroll then pcall(Addons.raid.setAbyssReroll, value) end
    saveConfig()
end)
uiRefs.raidAbyssReroll = abyssRerollToggle
Fn.addDesc(addR, "cardAbyssStopFloor", "cardAbyssStopFloorDesc")
local abyssStopInput = Fn.makeNumberInput(addR, "cardAbyssStopFloor", CFG.raidAbyssStopFloor, 0, 999, function(v)
    CFG.raidAbyssStopFloor = v
    if Addons.raid and Addons.raid.setAbyssStopFloor then pcall(Addons.raid.setAbyssStopFloor, v) end
end)
uiRefs.raidAbyssStopFloor = abyssStopInput
Fn.addDesc(addR, "cardAbyssHealPct", "cardAbyssHealPctDesc")
local abyssHealInput = Fn.makeNumberInput(addR, "cardAbyssHealPct", CFG.raidAbyssHealPct, 10, 95, function(v)
    CFG.raidAbyssHealPct = v
    if Addons.raid and Addons.raid.setAbyssHealPct then pcall(Addons.raid.setAbyssHealPct, v) end
end)
uiRefs.raidAbyssHealPct = abyssHealInput
Fn.addDesc(addR, "cardAbyssDiff", "cardAbyssDiffDesc")
local abyssDiffInput = Fn.makeNumberInput(addR, "cardAbyssDiff", CFG.abyssDiff, 1, 15, function(v)
    CFG.abyssDiff = v
    if Addons.raid and Addons.raid.setAbyssDiff then pcall(Addons.raid.setAbyssDiff, v) end
end)
uiRefs.abyssDiff = abyssDiffInput
Fn.addDesc(addR, "cardAbyssSize", "cardAbyssSizeDesc")
local abyssSizeInput = Fn.makeNumberInput(addR, "cardAbyssSize", CFG.abyssSize, 1, 4, function(v)
    CFG.abyssSize = v
    if Addons.raid and Addons.raid.setAbyssSize then pcall(Addons.raid.setAbyssSize, v) end
end)
uiRefs.abyssSize = abyssSizeInput
local abyssLeaveBtn = addR:Button({
    Name = Fn.L("cardAbyssLeave"),
    Callback = function()
        if Addons.raid and Addons.raid.leave then
            local ok, err = Addons.raid.leave()
            print("[AutoRaid] leave ok=" .. tostring(ok) .. " " .. tostring(err))
        end
    end,
})
Fn.addLoc(abyssLeaveBtn, "Button", "cardAbyssLeave")

-- Combat: Multi-Activity
addR = tabRaid:Section({ Side = "Left", SubTab = "Multi-Activity" })
local hdrMulti = addR:Header({ Name = "MULTI-ACTIVITY" })
Fn.addDesc(addR, "cardMulti", "cardMultiDesc")
local multiToggle = Fn.makeToggle(addR, "cardMulti", CFG.autoMulti, function(value)
    CFG.autoMulti = value
    if Addons.multi and Addons.multi.setEnabled then pcall(Addons.multi.setEnabled, value) end
    saveConfig()
end)
uiRefs.autoMulti = multiToggle
Fn.addDesc(addR, "cardMultiAbyssMin", "cardMultiAbyssMinDesc")
local multiAbyssInput = Fn.makeNumberInput(addR, "cardMultiAbyssMin", CFG.multiAbyssMin, 1, 180, function(v)
    CFG.multiAbyssMin = v
    if Addons.multi and Addons.multi.setAbyssMin then pcall(Addons.multi.setAbyssMin, v) end
end)
uiRefs.multiAbyssMin = multiAbyssInput
Fn.addDesc(addR, "cardMultiDungeonMin", "cardMultiDungeonMinDesc")
local multiDungeonInput = Fn.makeNumberInput(addR, "cardMultiDungeonMin", CFG.multiDungeonMin, 1, 180, function(v)
    CFG.multiDungeonMin = v
    if Addons.multi and Addons.multi.setDungeonMin then pcall(Addons.multi.setDungeonMin, v) end
end)
uiRefs.multiDungeonMin = multiDungeonInput

-- Misc & QoL: Auto Reroll Race
addR = tabMisc:Section({ Side = "Left", SubTab = "Race" })
local hdrRace = addR:Header({ Name = Fn.L("grpRace") })
Fn.addLoc(hdrRace, "Header", "grpRace")
Fn.addDesc(addR, "cardRaceReroll", "cardRaceRerollDesc")
local raceRerollToggle = Fn.makeToggle(addR, "cardRaceReroll", CFG.autoRerollRace, function(value)
    CFG.autoRerollRace = value and true or false
    if Addons.race and Addons.race.setEnabled then pcall(Addons.race.setEnabled, value) end
    saveConfig()
end)
uiRefs.autoRerollRace = raceRerollToggle
Fn.addDesc(addR, "cardRaceTargets", "cardRaceTargetsDesc")
local raceDrop = addR:Dropdown({
    Name = Fn.L("cardRaceTargets"),
    Search = true,
    Multi = true,
    Required = false,
    Options = {},
    Callback = function(sel)
        if uiSyncing then return end
        if type(sel) ~= "table" then sel = {} end
        local arr, seen = {}, {}
        for name in pairs(sel) do
            if type(name) == "string" and name ~= "" and not seen[name] then
                seen[name] = true
                arr[#arr + 1] = name
            end
        end
        table.sort(arr)
        CFG.raceTargets = arr
        if Addons.race and Addons.race.setTargets then pcall(Addons.race.setTargets, arr) end
        saveConfig()
        refreshUI()
    end,
})
Fn.addLoc(raceDrop, "Dropdown", "cardRaceTargets")
raceDrop._onOpen = function()
    if refreshUI then refreshUI() end
end
uiRefs.raceDrop = raceDrop
local raceRefreshBtn = addR:Button({
    Name = Fn.L("refreshRaces"),
    Callback = function()
        if Addons.race and Addons.race.refresh then pcall(Addons.race.refresh) end
        if refreshUI then refreshUI() end
    end,
})
Fn.addLoc(raceRefreshBtn, "Button", "refreshRaces")
Fn.addDesc(addR, "cardRaceNow", "cardRaceNowDesc")
local raceNowBtn = addR:Button({
    Name = Fn.L("cardRaceNow"),
    Callback = function()
        if Addons.race and Addons.race.rerollOnce then
            local ok, res = Addons.race.rerollOnce()
            print("[AutoRace] manual reroll ok=" .. tostring(ok) .. " race=" .. tostring(res))
        end
    end,
})
Fn.addLoc(raceNowBtn, "Button", "cardRaceNow")

-- Misc: Fun (Noclip)
addR = tabMisc:Section({ Side = "Left", SubTab = "Fun" })
local hdrFun = addR:Header({ Name = "FUN" })
Fn.addDesc(addR, "cardNoclip", "cardNoclipDesc")
local noclipToggle = Fn.makeToggle(addR, "cardNoclip", CFG.noclip, function(value)
    CFG.noclip = value
    if Addons.noclip and Addons.noclip.setEnabled then pcall(Addons.noclip.setEnabled, value) end
    saveConfig()
end)
uiRefs.noclip = noclipToggle

-- Setting: Themes
addR = tabSetting:Section({ Side = "Left", SubTab = "Themes" })
local hdrThemes = addR:Header({ Name = "THEMES" })
Fn.addDesc(addR, "cardUiTheme", "cardUiThemeDesc")
local uiThemeDrop = Fn.makeSingle(addR, "cardUiTheme", function(value)
    CFG.uiTheme = value
    if win and win.ApplyTheme then pcall(win.ApplyTheme, value) end
    saveConfig()
end)
uiRefs.uiTheme = uiThemeDrop
Fn.addDesc(addR, "cardUiOpacity", "cardUiOpacityDesc")
local uiOpacityInput = Fn.makeNumberInput(addR, "cardUiOpacity", math.floor((tonumber(CFG.uiOpacity) or 0) * 100), 0, 80, function(v)
    CFG.uiOpacity = v / 100
    if win and win.SetOpacity then pcall(win.SetOpacity, CFG.uiOpacity) end
    saveConfig()
end)
uiRefs.uiOpacity = uiOpacityInput

-- เรียง subtab ของแท็บ Raid & Dungeon (ลำดับ subtab = ลำดับที่ section ถูกสร้างใน sectionList)
do
    local raidOrder = { Raid = 1, Abyss = 2, Dungeon = 3, ["Multi-Activity"] = 4 }
    local decorated = {}
    for i, sec in ipairs(tabRaid.sectionList) do
        decorated[i] = { sec = sec, i = i }
    end
    table.sort(decorated, function(a, b)
        local oa, ob = raidOrder[a.sec.subTab] or 99, raidOrder[b.sec.subTab] or 99
        if oa ~= ob then return oa < ob end
        return a.i < b.i
    end)
    for i, d in ipairs(decorated) do tabRaid.sectionList[i] = d.sec end
end

Fn.buildRightSection(homeTop)
if (CFG.uiTheme or "Dark Red") ~= "Aether" then pcall(function() win:ApplyTheme(CFG.uiTheme) end) end
if (tonumber(CFG.uiOpacity) or 0) > 0 then pcall(function() win:SetOpacity(CFG.uiOpacity) end) end

tabHome:Select()

syncToggle = function(obj, state)
    if obj and obj:GetState() ~= (state and true or false) then
        obj:UpdateState(state and true or false)
    end
end

syncInput = function(obj, text)
    if obj and obj:GetInput() ~= text then
        obj:UpdateText(text, true)
    end
end

refreshUI = function()
    if unloading or not win then return end
    uiSyncing = true

    -- sync addon values into CFG (same as old UI)
    if Addons.parry then
        if Addons.parry.getEnabled then CFG.autoParry = Addons.parry.getEnabled() and true or false end
        if Addons.parry.getDelay then CFG.parryDelayMs = Addons.parry.getDelay() end
    end
    if Addons.comet then
        if Addons.comet.getEnabled then CFG.autoComet = Addons.comet.getEnabled() and true or false end
        if Addons.comet.getHitDelay then CFG.cometDelayMs = Addons.comet.getHitDelay() end
    end
    if Addons.santa then
        if Addons.santa.getEnabled then CFG.autoSantaGift = Addons.santa.getEnabled() and true or false end
        if Addons.santa.getTimeout then CFG.santaGiftTimeout = Addons.santa.getTimeout() end
    end
    if Addons.boss then
        if Addons.boss.getEnabled then CFG.autoBoss = Addons.boss.getEnabled() and true or false end
        if Addons.boss.getBossName then CFG.bossName = Addons.boss.getBossName() end
        -- CFG.bossTier ใช้เก็บ Tier ของ Skeleton King (ช่องเดิม) แยกจากบอสตัวอื่น
        if Addons.boss.getTierFor then
            local okSk, skTier = pcall(Addons.boss.getTierFor, "Skeleton King")
            if okSk and type(skTier) == "number" then CFG.bossTier = skTier end
        elseif Addons.boss.getTier then
            CFG.bossTier = Addons.boss.getTier()
        end
        if Addons.boss.getCooldownWait then CFG.bossCooldown = Addons.boss.getCooldownWait() end
        if Addons.boss.getTravelMode then
            local okM, mode = pcall(Addons.boss.getTravelMode)
            if okM and (mode == "waypoint" or mode == "tween") then CFG.bossTravelMode = mode end
        end
    end
    if Addons.potion then
        if Addons.potion.getEnabled then CFG.autoPotion = Addons.potion.getEnabled() and true or false end
        if Addons.potion.getInterval then CFG.potionIntervalMin = Addons.potion.getInterval() end
        if Addons.potion.getBuyCount then CFG.potionBuyCount = Addons.potion.getBuyCount() end
    end
    if Addons.forge then
        if Addons.forge.getEnabled then CFG.autoForge = Addons.forge.getEnabled() and true or false end
        if Addons.forge.getItemType then CFG.forgeItemType = Addons.forge.getItemType() end
        if Addons.forge.getOresPerForge then CFG.forgeOresPerCraft = Addons.forge.getOresPerForge() end
        if Addons.forge.getPerfect then CFG.forgePerfect = Addons.forge.getPerfect() and true or false end
        if Addons.forge.getMelt then CFG.forgeMelt = Addons.forge.getMelt() and true or false end
        if Addons.forge.getPour then CFG.forgePour = Addons.forge.getPour() and true or false end
        if Addons.forge.getMold then CFG.forgeMold = Addons.forge.getMold() and true or false end
        if Addons.forge.getHammer then CFG.forgeHammer = Addons.forge.getHammer() and true or false end
        if Addons.forge.getAccept then CFG.forgeAccept = Addons.forge.getAccept() and true or false end
    end
    if Addons.claim then
        if Addons.claim.getCodex then CFG.autoClaimCodex = Addons.claim.getCodex() and true or false end
        if Addons.claim.getMail then CFG.autoClaimMail = Addons.claim.getMail() and true or false end
        if Addons.claim.getLevel then CFG.autoClaimLevel = Addons.claim.getLevel() and true or false end
        if Addons.claim.getMedal then CFG.autoClaimMedal = Addons.claim.getMedal() and true or false end
        if Addons.claim.getQuestBoard then CFG.autoClaimQuestBoard = Addons.claim.getQuestBoard() and true or false end
        if Addons.claim.getDaily then CFG.autoClaimDaily = Addons.claim.getDaily() and true or false end
        if Addons.claim.getAltar then CFG.autoClaimAltar = Addons.claim.getAltar() and true or false end
        if Addons.claim.getGroup then CFG.autoClaimGroup = Addons.claim.getGroup() and true or false end
        if Addons.claim.getSeasonal then CFG.autoClaimSeasonal = Addons.claim.getSeasonal() and true or false end
        if Addons.claim.getSeasonalMinReady then CFG.autoClaimSeasonalMinReady = Addons.claim.getSeasonalMinReady() end
        if Addons.claim.getSeasonalPoll then CFG.autoClaimSeasonalPoll = Addons.claim.getSeasonalPoll() end
        if Addons.claim.getReturning then CFG.autoClaimReturning = Addons.claim.getReturning() and true or false end
        if Addons.claim.getInterval then CFG.claimInterval = Addons.claim.getInterval() end
    end
    if Addons.extras then
        if Addons.extras.getMastery then CFG.autoExMastery = Addons.extras.getMastery() and true or false end
        if Addons.extras.getCraft then CFG.autoExCraft = Addons.extras.getCraft() and true or false end
        if Addons.extras.getGuild then CFG.autoExGuild = Addons.extras.getGuild() and true or false end
        if Addons.extras.getEventChest then CFG.autoExEventChest = Addons.extras.getEventChest() and true or false end
        if Addons.extras.getAccessory then CFG.autoExAccessory = Addons.extras.getAccessory() and true or false end
        if Addons.extras.getEnhance then CFG.autoExEnhance = Addons.extras.getEnhance() and true or false end
        if Addons.extras.getRestartWarn then CFG.autoExRestartWarn = Addons.extras.getRestartWarn() and true or false end
        if Addons.extras.getInterval then CFG.autoExInterval = Addons.extras.getInterval() end
        if Addons.extras.getRunes then CFG.autoExRunes = Addons.extras.getRunes() and true or false end
        if Addons.extras.getSealFailStack then CFG.autoExSeal = Addons.extras.getSealFailStack() and true or false end
        if Addons.extras.getEnhanceMinChance then CFG.autoExEnhanceMinChance = Addons.extras.getEnhanceMinChance() end
    end
    if Addons.multi then
        -- ไม่ดึง enabled จาก addon กลับมาเขียนทับ CFG.autoMulti (ค่าเซฟจะหายตอนโหลด)
        if Addons.multi.getAbyssMin then CFG.multiAbyssMin = Addons.multi.getAbyssMin() end
        if Addons.multi.getDungeonMin then CFG.multiDungeonMin = Addons.multi.getDungeonMin() end
    end
    if Addons.dungeon then
        if Addons.dungeon.getEnabled then CFG.autoDungeon = Addons.dungeon.getEnabled() and true or false end
        if Addons.dungeon.getIndex then CFG.dungeonIndex = Addons.dungeon.getIndex() end
        if Addons.dungeon.getTier then CFG.dungeonTier = Addons.dungeon.getTier() end
        if Addons.dungeon.getDelay then CFG.dungeonDelay = Addons.dungeon.getDelay() end
        if Addons.dungeon.getStay then CFG.dungeonStay = Addons.dungeon.getStay() end
    end
    if Addons.raid then
        if Addons.raid.getRaidEnabled then CFG.autoRaid = Addons.raid.getRaidEnabled() and true or false
        elseif Addons.raid.getEnabled then CFG.autoRaid = Addons.raid.getEnabled() and true or false end
        if Addons.raid.getAbyssEnabled then CFG.autoAbyss = Addons.raid.getAbyssEnabled() and true or false end
        if Addons.raid.getMode then CFG.raidMode = Addons.raid.getMode() end
        if Addons.raid.getDelay then CFG.raidDelay = Addons.raid.getDelay() end
        if Addons.raid.getMaxSec then CFG.raidMaxSec = Addons.raid.getMaxSec() end
        if Addons.raid.getRaidDiff then CFG.raidDiff = Addons.raid.getRaidDiff() end
        if Addons.raid.getRaidSize then CFG.raidSize = Addons.raid.getRaidSize() end
        if Addons.raid.getAbyssDiff then CFG.abyssDiff = Addons.raid.getAbyssDiff() end
        if Addons.raid.getAbyssSize then CFG.abyssSize = Addons.raid.getAbyssSize() end
        if Addons.raid.getRevive then CFG.raidAutoRevive = Addons.raid.getRevive() and true or false end
        if Addons.raid.getVote then CFG.raidAutoVote = Addons.raid.getVote() and true or false end
        if Addons.raid.getSkipCutscene then CFG.raidSkipCutscene = Addons.raid.getSkipCutscene() and true or false end
        if Addons.frostbound and Addons.frostbound.isEnabled then CFG.autoFrostbound = Addons.frostbound.isEnabled() and true or false end
        if Addons.frostbound and Addons.frostbound.getAutoRetry then CFG.frostboundAutoRetry = Addons.frostbound.getAutoRetry() and true or false end
        if Addons.raid.getAutoRetry then CFG.raidAutoRetry = Addons.raid.getAutoRetry() and true or false end
        if Addons.raid.getAbyssPick then CFG.raidAbyssPick = Addons.raid.getAbyssPick() and true or false end
        if Addons.raid.getAbyssReroll then CFG.raidAbyssReroll = Addons.raid.getAbyssReroll() and true or false end
        if Addons.raid.getAbyssStopFloor then CFG.raidAbyssStopFloor = Addons.raid.getAbyssStopFloor() end
        if Addons.raid.getAbyssHealPct then CFG.raidAbyssHealPct = Addons.raid.getAbyssHealPct() end
    end

    local mobMode = (CFG.mode == "mob")
    win:UpdateTitle(Fn.L("title"))
    win:UpdateSubtitle(mobMode and Fn.L("tabMonsterDesc") or Fn.L("tabRockDesc"))
    for _, t in ipairs(mainTabs) do
        if t.nameKey and t.label then t.label.Text = Fn.L(t.nameKey) end
    end

    for _, e in ipairs(uiRefs.loc) do
        if e.kind == "Header" or e.kind == "Button" then
            e.obj:UpdateName(Fn.L(e.key))
        elseif e.kind == "Label" then
            e.obj:UpdateName(Fn.L(e.key))
        elseif e.kind == "Paragraph" then
            e.obj:UpdateHeader(Fn.L(e.key))
            if e.bodyKey then e.obj:UpdateBody(Fn.L(e.bodyKey)) end
        elseif e.kind == "Toggle" then
            e.obj:UpdateName(Fn.L(e.key))
        elseif e.kind == "Input" then
            e.obj:UpdateName(Fn.L(e.key))
        elseif e.kind == "Dropdown" then
            e.obj:UpdateName(Fn.L(e.key))
        end
    end
    if uiRefs.guildBossRender then uiRefs.guildBossRender() end
    if uiRefs.mapCheckRender then uiRefs.mapCheckRender() end

    -- toggles and inputs
    syncToggle(uiRefs.autoSell, CFG.autoSell)
    syncToggle(uiRefs.sellEssence, CFG.sellEssence)
    syncToggle(uiRefs.sellRune, CFG.sellRune)
    syncToggle(uiRefs.sellQuest, CFG.sellQuest)
    syncToggle(uiRefs.sellConsumables, CFG.sellConsumables)
    syncToggle(uiRefs.hitCrit, CFG.hitCrit)
    syncToggle(uiRefs.autoParry, CFG.autoParry)
    syncToggle(uiRefs.autoComet, CFG.autoComet)
    syncToggle(uiRefs.autoSantaGift, CFG.autoSantaGift)
    syncToggle(uiRefs.autoBoss, CFG.autoBoss)
    syncToggle(uiRefs.autoPotion, CFG.autoPotion)
    syncInput(uiRefs.potionIntervalMin, tostring(CFG.potionIntervalMin))
    syncInput(uiRefs.potionBuyCount, tostring(CFG.potionBuyCount))
    syncToggle(uiRefs.autoForge, CFG.autoForge)
    syncToggle(uiRefs.forgePerfect, CFG.forgePerfect)
    syncToggle(uiRefs.forgeMelt, CFG.forgeMelt)
    syncToggle(uiRefs.forgePour, CFG.forgePour)
    syncToggle(uiRefs.forgeMold, CFG.forgeMold)
    syncToggle(uiRefs.forgeHammer, CFG.forgeHammer)
    syncToggle(uiRefs.forgeAccept, CFG.forgeAccept)
    syncToggle(uiRefs.autoClaimCodex, CFG.autoClaimCodex)
    syncToggle(uiRefs.autoClaimMail, CFG.autoClaimMail)
    syncToggle(uiRefs.autoClaimLevel, CFG.autoClaimLevel)
    syncToggle(uiRefs.autoClaimMedal, CFG.autoClaimMedal)
    syncToggle(uiRefs.autoClaimQuestBoard, CFG.autoClaimQuestBoard)
    syncInput(uiRefs.claimInterval, tostring(CFG.claimInterval))
    syncToggle(uiRefs.autoClaimDaily, CFG.autoClaimDaily)
    syncToggle(uiRefs.autoClaimAltar, CFG.autoClaimAltar)
    syncToggle(uiRefs.autoClaimGroup, CFG.autoClaimGroup)
    syncToggle(uiRefs.autoClaimSeasonal, CFG.autoClaimSeasonal)
    syncInput(uiRefs.autoClaimSeasonalMinReady, tostring(CFG.autoClaimSeasonalMinReady))
    syncInput(uiRefs.autoClaimSeasonalPoll, tostring(CFG.autoClaimSeasonalPoll))
    syncToggle(uiRefs.autoClaimReturning, CFG.autoClaimReturning)
    syncToggle(uiRefs.autoDungeon, CFG.autoDungeon)
    syncInput(uiRefs.dungeonIndex, tostring(CFG.dungeonIndex))
    syncInput(uiRefs.dungeonTier, tostring(CFG.dungeonTier))
    syncInput(uiRefs.dungeonDelay, tostring(CFG.dungeonDelay))
    syncInput(uiRefs.dungeonStay, tostring(CFG.dungeonStay))
    syncToggle(uiRefs.autoRaid, CFG.autoRaid)
    syncToggle(uiRefs.autoAbyss, CFG.autoAbyss)
    if uiRefs.autoFrostbound then syncToggle(uiRefs.autoFrostbound, CFG.autoFrostbound) end
    if uiRefs.autoFrostboundRetry then syncToggle(uiRefs.autoFrostboundRetry, CFG.frostboundAutoRetry) end
    if uiRefs.frostboundDifficulty then
        pcall(function()
            uiRefs.frostboundDifficulty:ClearOptions()
            uiRefs.frostboundDifficulty:InsertOptions({ "Normal (1)", "Hard (2)" })
            uiRefs.frostboundDifficulty:UpdateSelection((CFG.frostboundDifficulty == 1) and "Normal (1)" or "Hard (2)")
        end)
    end
    if uiRefs.frostboundPartySize then syncInput(uiRefs.frostboundPartySize, tostring(CFG.frostboundPartySize or 1)) end
    if uiRefs.frostboundSleighRadius then syncInput(uiRefs.frostboundSleighRadius, tostring(CFG.frostboundSleighRadius or 10)) end
    syncInput(uiRefs.raidDelay, tostring(CFG.raidDelay))
    syncInput(uiRefs.raidMaxSec, tostring(CFG.raidMaxSec))
    if uiRefs.raidDiff then syncInput(uiRefs.raidDiff, tostring(CFG.raidDiff or 1)) end
    if uiRefs.raidSize then syncInput(uiRefs.raidSize, tostring(CFG.raidSize or 1)) end
    if uiRefs.abyssDiff then syncInput(uiRefs.abyssDiff, tostring(CFG.abyssDiff or 1)) end
    if uiRefs.abyssSize then syncInput(uiRefs.abyssSize, tostring(CFG.abyssSize or 1)) end
    syncToggle(uiRefs.autoExMastery, CFG.autoExMastery)
    syncToggle(uiRefs.autoExCraft, CFG.autoExCraft)
    syncToggle(uiRefs.autoExGuild, CFG.autoExGuild)
    syncToggle(uiRefs.autoExEventChest, CFG.autoExEventChest)
    syncToggle(uiRefs.autoExAccessory, CFG.autoExAccessory)
    syncToggle(uiRefs.autoExEnhance, CFG.autoExEnhance)
    syncToggle(uiRefs.autoExRestartWarn, CFG.autoExRestartWarn)
    syncInput(uiRefs.extrasInterval, tostring(CFG.autoExInterval))
    syncToggle(uiRefs.autoExRunes, CFG.autoExRunes)
    syncToggle(uiRefs.autoExSeal, CFG.autoExSeal)
    syncInput(uiRefs.autoExEnhanceMin, tostring(math.floor((tonumber(CFG.autoExEnhanceMinChance) or 0.5) * 100)))
    syncToggle(uiRefs.raidAutoRevive, CFG.raidAutoRevive)
    syncToggle(uiRefs.raidAutoVote, CFG.raidAutoVote)
    syncToggle(uiRefs.raidSkipCutscene, CFG.raidSkipCutscene)
    syncToggle(uiRefs.raidAbyssPick, CFG.raidAbyssPick)
    syncToggle(uiRefs.raidAbyssReroll, CFG.raidAbyssReroll)
    syncInput(uiRefs.raidAbyssStopFloor, tostring(CFG.raidAbyssStopFloor))
    syncInput(uiRefs.raidAbyssHealPct, tostring(CFG.raidAbyssHealPct))
    syncToggle(uiRefs.autoMulti, CFG.autoMulti)
    syncInput(uiRefs.multiAbyssMin, tostring(CFG.multiAbyssMin))
    syncInput(uiRefs.multiDungeonMin, tostring(CFG.multiDungeonMin))
    syncInput(uiRefs.uiOpacity, tostring(math.floor((tonumber(CFG.uiOpacity) or 0) * 100)))
    if uiRefs.uiTheme then
        local thOpts = { "Dark Red", "Aether", "Light", "Midnight", "Emerald", "Sakura" }
        Fn.syncDropdownOptions(uiRefs.uiTheme, thOpts)
        local curTheme = CFG.uiTheme or "Dark Red"
        local found = false
        for _, nm in ipairs(thOpts) do if nm == curTheme then found = true end end
        uiRefs.uiTheme:UpdateSelection(found and curTheme or "Dark Red")
    end
    syncInput(uiRefs.forgeOres, tostring(CFG.forgeOresPerCraft))
    -- forge ores dropdown
    if uiRefs.forgeOreDrop then
        local foOpts = Fn.buildForgeOreOptions()
        Fn.syncDropdownOptions(uiRefs.forgeOreDrop, foOpts)
        local selKeys = {}
        if Addons.forge and Addons.forge.getSelectedOres then
            local ok, sel = pcall(Addons.forge.getSelectedOres)
            if ok and type(sel) == "table" then
                for _, n in ipairs(sel) do selKeys[Fn.oreNameKey(n)] = true end
            end
        end
        uiRefs.forgeOreDrop:UpdateSelection(Fn.pickSelected(foOpts, function(n) return selKeys[Fn.oreNameKey(n)] == true end))
    end
    if uiRefs.forgeType then
        local fOpts = { "Weapon", "Armor", "Golem" }
        Fn.syncDropdownOptions(uiRefs.forgeType, fOpts)
        local curType = (CFG.forgeItemType == "Armor" or CFG.forgeItemType == "Golem") and CFG.forgeItemType or "Weapon"
        uiRefs.forgeType:UpdateSelection(curType)
    end
    syncInput(uiRefs.keepOre, tostring(CFG.keepOre))
    if uiRefs.sellInterval then uiRefs.sellInterval:UpdateValue(math.clamp(math.floor(tonumber(CFG.sellInterval) or 60), 1, 180)) end
    syncInput(uiRefs.parryDelayMs, tostring(CFG.parryDelayMs))
    syncInput(uiRefs.cometDelayMs, tostring(CFG.cometDelayMs))
    syncInput(uiRefs.santaGiftTimeout, tostring(CFG.santaGiftTimeout))
    if uiRefs.bossTarget then
        local bossOpts = { Fn.L("bossTargetSkeleton"), Fn.L("bossTargetGolem"), Fn.L("bossTargetAsura") }
        Fn.syncDropdownOptions(uiRefs.bossTarget, bossOpts)
        local bossSel = {}
        if Addons.boss and Addons.boss.getBossList then
            local okList, list = pcall(Addons.boss.getBossList)
            if okList and type(list) == "table" then
                for _, n in ipairs(list) do bossSel[n] = true end
            end
        else
            bossSel[CFG.bossName] = true
        end
        uiRefs.bossTarget:UpdateSelection(Fn.pickSelected(bossOpts, function(label)
            return bossSel[Fn.bossNameFromLabel(label)] == true
        end))
    end
    if uiRefs.bossTravelDrop then
        local travelOpts = { Fn.L("bossTravelWaypoint"), Fn.L("bossTravelTween") }
        Fn.syncDropdownOptions(uiRefs.bossTravelDrop, travelOpts)
        local curMode = CFG.bossTravelMode
        if Addons.boss and Addons.boss.getTravelMode then
            local okM, mode = pcall(Addons.boss.getTravelMode)
            if okM and type(mode) == "string" then curMode = mode end
        end
        uiRefs.bossTravelDrop:UpdateSelection(curMode == "tween" and Fn.L("bossTravelTween") or Fn.L("bossTravelWaypoint"))
    end
    if uiRefs.bossTierSk then
        local gotTier = CFG.bossTier or 1
        if Addons.boss and Addons.boss.getTierFor then
            local okT, vT = pcall(Addons.boss.getTierFor, "Skeleton King")
            if okT and type(vT) == "number" then gotTier = vT end
        end
        syncInput(uiRefs.bossTierSk, tostring(gotTier))
    end
    if uiRefs.bossTierGolem then
        local gotTier = 1
        if Addons.boss and Addons.boss.getTierFor then
            local okT, vT = pcall(Addons.boss.getTierFor, "Golem")
            if okT and type(vT) == "number" then gotTier = vT end
        end
        syncInput(uiRefs.bossTierGolem, tostring(gotTier))
    end
    if uiRefs.bossTierAsura then
        local gotTier = 3
        if Addons.boss and Addons.boss.getTierFor then
            local okT, vT = pcall(Addons.boss.getTierFor, "Asura's Incarnate")
            if okT and type(vT) == "number" then gotTier = vT end
        end
        syncInput(uiRefs.bossTierAsura, tostring(gotTier))
    end
    syncInput(uiRefs.bossCooldown, tostring(CFG.bossCooldown))
    if uiRefs.islandLoader then
        local typing = false
        pcall(function() typing = UserInputService:GetFocusedTextBox() ~= nil end)
        if not typing then syncInput(uiRefs.islandLoader, CFG.loaderUrl or "") end
    end
    if uiRefs.tweenSpeed then uiRefs.tweenSpeed:UpdateValue(CFG.tweenSpeed) end
    if uiRefs.attackSideDrop then
        local aOpts = { Fn.L("valSideTop"), Fn.L("valSideSide"), Fn.L("valSideBottom") }
        Fn.syncDropdownOptions(uiRefs.attackSideDrop, aOpts)
        local cur = CFG.attackSide == "side" and Fn.L("valSideSide")
            or (CFG.attackSide == "bottom" and Fn.L("valSideBottom") or Fn.L("valSideTop"))
        uiRefs.attackSideDrop:UpdateSelection(cur)
    end
    syncInput(uiRefs.attackOffsetX, tostring(CFG.attackOffsetX))
    syncInput(uiRefs.attackOffsetY, tostring(CFG.attackOffsetY))
    syncInput(uiRefs.attackOffsetZ, tostring(CFG.attackOffsetZ))

    -- mode dropdowns
    local mOpts = Fn.modeOptions()
    local mSel = mobMode and Fn.L("valMob") or Fn.L("valMine")
    for _, drop in ipairs(uiRefs.modeDrops) do
        Fn.syncDropdownOptions(drop, mOpts)
        drop:UpdateSelection(mSel)
    end

    -- language dropdowns
    local lOpts = { "ไทย", "English" }
    local lSel = (CFG.lang == "EN") and "English" or "ไทย"
    for _, drop in ipairs(uiRefs.langDrops) do
        Fn.syncDropdownOptions(drop, lOpts)
        drop:UpdateSelection(lSel)
    end

    -- loadout dropdowns
    local loOpts = Fn.loadoutOptions()
    local mineSel = Fn.loadoutOptionFor(CFG.mineLoadout)
    for _, drop in ipairs(uiRefs.mineLoadoutDrops) do
        Fn.syncDropdownOptions(drop, loOpts)
        drop:UpdateSelection(mineSel)
    end
    local mobSel = Fn.loadoutOptionFor(CFG.mobLoadout)
    for _, drop in ipairs(uiRefs.mobLoadoutDrops) do
        Fn.syncDropdownOptions(drop, loOpts)
        drop:UpdateSelection(mobSel)
    end

    -- zone dropdown
    local zOpts = Fn.buildZoneOptions()
    Fn.syncDropdownOptions(uiRefs.zoneDrop, zOpts)
    uiRefs.zoneDrop:UpdateSelection(Fn.pickSelected(zOpts, function(n) return selectedAreas[n] == true end))

    -- ore dropdown
    local oOpts = Fn.buildOreOptions()
    Fn.syncDropdownOptions(uiRefs.oreDrop, oOpts)
    uiRefs.oreDrop:UpdateSelection(Fn.pickSelected(oOpts, function(n) return Fn.isOreSelected(n) end))

    -- skip rocks dropdown
    local sOpts = Fn.buildSkipOptions()
    Fn.syncDropdownOptions(uiRefs.skipDrop, sOpts)
    uiRefs.skipDrop:UpdateSelection(Fn.pickSelected(sOpts, function(n) return Fn.isSkipRockName(n) end))

    -- sell rarity dropdown
    local rOpts = Fn.buildRarityOptions()
    Fn.syncDropdownOptions(uiRefs.rarityDrop, rOpts)
    uiRefs.rarityDrop:UpdateSelection(Fn.pickSelected(rOpts, function(n) return selectedSellRarities[n] == true end))

    -- mob dropdown
    local mbOpts = Fn.buildMobOptions()
    Fn.syncDropdownOptions(uiRefs.mobDrop, mbOpts)
    uiRefs.mobDrop:UpdateSelection(Fn.pickSelected(mbOpts, function(n) return selectedMobs[n] == true end))

    -- mob zone dropdown
    local mzOpts = Fn.buildMobZoneOptions()
    Fn.syncDropdownOptions(uiRefs.mobZoneDrop, mzOpts)
    uiRefs.mobZoneDrop:UpdateSelection(Fn.pickSelected(mzOpts, function(n) return selectedMobAreas[n] == true end))

    -- race dropdown
    if uiRefs.autoRerollRace then syncToggle(uiRefs.autoRerollRace, CFG.autoRerollRace) end
    if uiRefs.noclip then syncToggle(uiRefs.noclip, CFG.noclip) end
    if uiRefs.raceDrop then
        local rcOpts = Fn.buildRaceOptions()
        Fn.syncDropdownOptions(uiRefs.raceDrop, rcOpts)
        local raceSel = {}
        for _, n in ipairs(CFG.raceTargets or {}) do raceSel[n] = true end
        uiRefs.raceDrop:UpdateSelection(Fn.pickSelected(rcOpts, function(n) return raceSel[n] == true end))
    end

    -- start/stop labels
    local startText = CFG.mining and Fn.L("stop") or (mobMode and Fn.L("startMob") or Fn.L("start"))
    for _, btn in ipairs(uiRefs.startButtons) do
        btn:UpdateName(startText)
    end
    if not CFG.mining then setStatus(Fn.L("idle")) end

    saveConfig()
    uiSyncing = false
end

refreshUI()
Boot.advance(75)

-- อัปเดตรายชื่อโซน/แร่อัตโนมัติเมื่อเข้าอ่าว (ย้ายเกาะ/มีโซนใหม่) หรือ Index โหลดเสร็จ
-- ไม่ต้องเปิดลิสต์ก่อน ทำงานทุก 1 วิ และรีเฟรชเฉพาะตอนข้อมูลเปลี่ยน
local lastListSig = nil
task.spawn(function()
    while alive do
        task.wait(1)
        if alive then
            local sig, okSig
            okSig, sig = pcall(function()
                local islandKey = Fn.currentIsland()
                return tostring(islandKey) .. "#" .. table.concat(Fn.buildZoneOptions(), "|")
            end)
            local dirty = listsDirty
            listsDirty = false
            if okSig and (dirty or sig ~= lastListSig) then
                lastListSig = sig
                pcall(refreshUI)
            elseif not okSig then
                listsDirty = dirty
            end
        end
    end
end)

hideConn = UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed or not alive then return end
    if input.KeyCode == Enum.KeyCode.LeftControl then
        local cur = true
        if mainFrame and mainFrame.GetState then
            local ok, st = pcall(mainFrame.GetState)
            if ok then cur = st and true or false end
        end
        uiHidden = cur -- ถ้าตอนนี้แสดงอยู่ -> ซ่อน
        if mainFrame and mainFrame.SetState then
            mainFrame.SetState(mainFrame, not uiHidden)
        end
    end
end)
end

Boot.advance(45)
Fn.buildGui()
Boot.advance(80)

------------------------------------------------------------
-- Auto sell loop (ขายของในกระเป๋าตามรอบเวลา)
------------------------------------------------------------
function Fn.updateSellTimerText()
    local lab = uiRefs.sellTimerLabel
    if not lab then return end
    local now = Fn.wallNow()
    local line1
    if not CFG.autoSell then
        line1 = Fn.L("sellNextOff")
    elseif not CFG.mining then
        line1 = Fn.L("sellNextStopped")
    else
            local rem = CFG.sellInterval or 0
        if lastSellOres and lastSellOres > 0 then
            rem = math.max(0, math.ceil((lastSellOres + CFG.sellInterval) - now))
        end
        if rem <= 0 and Fn.addonBusy() then
            line1 = Fn.L("sellNextBusy")
        else
            line1 = Fn.L("sellNextIn"):format(rem)
        end
    end
    local st = lastSellInfo.state
    local line2
    if st == "ok" then
        line2 = Fn.L("sellLastOk"):format(lastSellInfo.items or 0)
    elseif st == "fail" then
        line2 = Fn.L("sellLastFail"):format(Fn.L(lastSellInfo.reasonKey or "sellError"))
    elseif st == "none" then
        line2 = Fn.L("sellLastNone")
    elseif st == "selling" then
        line2 = Fn.L("sellLastSelling")
    else
        line2 = Fn.L("sellLastNever")
    end
    if lastSellInfo.at > 0 and (st == "ok" or st == "fail" or st == "none") then
        line2 = line2 .. " (" .. Fn.L("sellAgo"):format(math.max(0, math.floor(now - lastSellInfo.at))) .. ")"
    end
    lab.UpdateName(lab, line1 .. "\n" .. line2)
end

task.spawn(function()
    while alive do
        Fn.trySellOres() -- เช็คเงื่อนไขครบในฟังก์ชันเดียว (autoSell / Start Farm / interval / addonBusy)
        task.wait(1)
    end
end)

task.spawn(function()
    while alive do
        pcall(Fn.updateSellTimerText)
        task.wait(0.5)
    end
end)

-- Regen: ถ้าเลือด <= 30% (ยกเว้นตอนขุดหิน) ลอยขึ้น Y=80 จนกว่าเลือด >= 90% แล้วบินลงกลับระดับเดิม
local regenLastPos = nil
task.spawn(function()
    if not Boot.waitReady() then return end
    while alive do
        local pct = Fn.hpPercent()
        if regenActive then
            if pct >= REGEN_TARGET then
                -- เลือดถึงเป้าแล้ว: บินลงจาก Y=80 กลับระดับเดิมก่อน (เดิมแค่ปิด flag -> ตัวค้างลอยอยู่ที่ Y=80)
                if hoverCF then
                    local p = hoverCF.Position
                    local goalY = (regenLastPos and regenLastPos.Y) or p.Y
                    regenGoal = Vector3.new(p.X, goalY, p.Z)
                    -- เทียบด้วยค่าคลาดเคลื่อนเล็กน้อย: ตำแหน่ง CFrame เป็น float32 อาจไม่ตรงเป๊ะ
                    if math.abs(p.Y - goalY) <= 0.05 then
                        regenActive = false
                        regenGoal = nil
                        regenLastPos = nil
                    end
                else
                    regenActive = false
                    regenGoal = nil
                    regenLastPos = nil
                end
            else
                if not hoverCF then Fn.startHover() end
                if hoverCF then
                    local p = hoverCF.Position
                    regenGoal = Vector3.new(p.X, REGEN_Y, p.Z)
                end
            end
        else
            -- ขุดหิน: ไม่ทริกเกอร์ regen
            local rockMining = (CFG.mining and CFG.mode ~= "mob")
            if pct <= REGEN_TRIGGER and not rockMining then
                regenActive = true
                if not hoverCF then Fn.startHover() end
                regenLastPos = hoverCF and hoverCF.Position or nil
                regenGoal = regenLastPos and Vector3.new(regenLastPos.X, REGEN_Y, regenLastPos.Z) or nil
            end
        end
        task.wait(0.1)
    end
end)

------------------------------------------------------------
-- 9) ปิดสคริปต์ / shutdown
------------------------------------------------------------
Addons.ms = {
    stop = function()
        alive = false
        CFG.mining = false
        RunService:UnbindFromRenderStep(HOVER_RENDER_STEP)
        if charConn then charConn:Disconnect() end
        if hideConn then hideConn:Disconnect() end
        if oreWatchConn then oreWatchConn:Disconnect() end
        if indexWatchConn then indexWatchConn:Disconnect() end
        Fn.releaseHover()
        if mainFrame and mainFrame.Unload then pcall(mainFrame.Unload) end
        Boot.cancel(true)
        if Addons.parry and Addons.parry.stop then pcall(Addons.parry.stop) end
        if Addons.boss and Addons.boss.stop then pcall(Addons.boss.stop) end
        if Addons.comet and Addons.comet.stop then pcall(Addons.comet.stop) end
        if Addons.santa and Addons.santa.stop then pcall(Addons.santa.stop) end
        if Addons.potion and Addons.potion.stop then pcall(Addons.potion.stop) end
        if Addons.forge and Addons.forge.stop then pcall(Addons.forge.stop) end
        if Addons.claim and Addons.claim.stop then pcall(Addons.claim.stop) end
        if Addons.dungeon and Addons.dungeon.stop then pcall(Addons.dungeon.stop) end
        if Addons.raid and Addons.raid.stop then pcall(Addons.raid.stop) end
        if Addons.frostbound and Addons.frostbound.destroy then pcall(Addons.frostbound.destroy) end
        if Addons.extras and Addons.extras.stop then pcall(Addons.extras.stop) end
        if Addons.multi and Addons.multi.stop then pcall(Addons.multi.stop) end
        if Addons.race and Addons.race.stop then pcall(Addons.race.stop) end
        if Addons.noclip and Addons.noclip.stop then pcall(Addons.noclip.stop) end
        Addons.collision.stop()
    end,
    setStatus = function(text)
        setStatus(text)
    end,
    refreshUI = function()
        if refreshUI then pcall(refreshUI) end
    end,
    -- true เมื่อกด Start Farm อยู่ในเมนู (addon ทุกตัวจะทำงานเฉพาะตอนนี้เท่านั้น)
    isRunning = function()
        return not Boot.loading and alive and CFG.mining == true
    end,
    -- เริ่มฟาร์มแทนการกดปุ่ม Start Farm (Auto Boss ใช้รันต่อหลังย้ายเกาะ)
    startFarm = function()
        if not CFG.mining then Fn.startMining() end
    end,
    getMode = function()
        return CFG.mode
    end,
    -- อ่านกระเป๋า Stash: คืนรายการ item ที่แสดงอยู่ใน grid และจำนวนต่อแท็บ
    scanStash = function()
        local counts = stash.counts()
        local items = stash.read()
        print("[ForgeMS][Stash] " .. stash.summary())
        for i, it in ipairs(items) do
            print(("[ForgeMS][Stash] #%d %s x%d fav=%s rarity=%s"):format(i, it.name, it.count, tostring(it.fav), tostring(it.rarity)))
        end
        return items, counts
    end,
    tweenTo = function(targetOrFn, stopDist, timeout, shouldContinue)
        return Fn.addonTweenTo(targetOrFn, stopDist, timeout, shouldContinue)
    end,
    faceTo = function(pos, force)
        return Fn.addonFaceTo(pos, force)
    end,
    -- ตีเป้าหมายแบบ Auto Farm (tween เข้าจุดยืนด้านที่เลือก + หันหน้า + ตีระหว่าง tween) ให้ addon ใช้
    combatAttack = function(partFn, opts)
        return combatAttack(partFn, opts)
    end,
    -- ยกเลิก tween/hover ปัจจุบัน (ใช้ก่อนเกมวาร์ป จะได้ไม่ lock CFrame ตัวละคร)
    cancelTween = function()
        Fn.releaseHover()
    end,
    getHitDelay = function()
        return CFG.hitDelay
    end,
    setHitDelay = function(v)
        CFG.hitDelay = math.clamp(tonumber(v) or CFG.hitDelay, 0, 2)
    end,
    -- ให้ addon ดึงข้อความตามภาษาที่เลือก (L) แทนการ hardcode
    getText = function(key)
        local ok, v = pcall(Fn.L, key)
        if ok and type(v) == "string" then return v end
        return nil
    end,
}
-- เก็บไว้ที่ genv แค่ตัวเดียว ให้สำเนาใหม่สั่งปิดสำเนาเก่าได้ตอนรันซ้ำ
genv.__ForgeMS = Addons.ms
--[[
  The Forge | Auto Features (merged addon)
  รวม 3 ฟีเจอร์ไว้ในไฟล์เดียว: Auto Parry + Auto Boss + Auto Comet
  Merged addon: Auto Parry + Auto Boss + Auto Comet in one file

  ฟีเจอร์ทั้งหมดถูกเพิ่มเป็นการ์ดในเมนู ForgeMineSell เดิมของ TheForge
  ไม่มีหน้าต่าง UI แยก (ใช้ UI เดิมเท่านั้น)

  ปุ่มลัด / hotkeys:
    P = เปิด/ปิด Auto parry
    B = เปิด/ปิด Auto boss
    C = เปิด/ปิด Auto comet

  ลำดับความสำคัญ:
    Auto comet (CometRock) -> Auto boss (เมื่อไม่ติด cooldown) -> farm rock / farm monster ของ TheForge
    AutoBoss จะหยุดรอเมื่อมี Comet Rock
    AutoBoss จะเปิด Auto parry ให้เองระหว่างสู้บอส
    ถ้าบอสติด cooldown ฟีเจอร์จะกลับไป farm rock / farm monster ต่อ แล้วกลับมาตีบอสเมื่อ cooldown หมด
]]

-- ============================================================
-- 1) AUTO PARRY
-- ============================================================

;(function()
--[[
  The Forge | Auto Parry (addon)
  ใช้ร่วมกับ TheForge.lua / use together with TheForge.lua

  วิธีใช้ / how to use:
    1) รัน TheForge.lua ก่อน
    2) รันสคริปต์นี้ "หลัง" TheForge.lua
    3) การ์ด Auto parry จะโผล่ในเมนูของ TheForge
       ถ้าไม่เจอเมนู จะสร้างกล่องเล็กๆ ให้แทน

  ทำอะไร:
    - เฝ้ามอนใน workspace.Living ที่กำลังโจมตี (Status.Attacking)
    - เฝ้าอนิเมชันโจมตีของมอน (ชื่อมี attack/slash/swing/...)
    - แตะ F หลายจังหวะในหน้าต่างโจมตี เพื่อให้โดนจังหวะ parry
    - หันหน้าหามอนก่อน parry (บล็อกได้เฉพาะด้านหน้า)
    - ใช้ได้เมื่อถืออาวุธเท่านั้น (ไม่ใช่พิกแอกซ์)
    - เปิด/ปิดด้วยการ์ด หรือปุ่ม P

  หมายเหตุ:
    - ถ้าเกมต้องเปิด Shift-Lock ก่อนบล็อก ให้กด Ctrl เองก่อน
      (สคริปต์ไม่กด Ctrl ให้ เพราะ TheForge ใช้ Ctrl ซ่อนเมนู)
    - ถ้าแตะแล้วบล็อกก่อนจังหวะ ให้เพิ่มค่า Delay (ms)
    - ถ้าโดนตี ให้ลดค่า Delay (ms)
]]

if not game:IsLoaded() then game.Loaded:Wait() end

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")
local RS = game:GetService("ReplicatedStorage")
local lp = Players.LocalPlayer

local okVIM, VIM = pcall(function()
    return game:GetService("VirtualInputManager")
end)
if not okVIM then VIM = nil end

------------------------------------------------------------
-- 1) CONFIG
------------------------------------------------------------
local CFG = {
    enabled = false,     -- เริ่มปิดก่อน (รันครั้งแรกทุกอย่างปิด)
    range = 16,          -- ระยะมอน (studs)
    delayMs = 120,       -- แตะครั้งแรกหลังมอนเริ่มโจมตี (ms)
    windowMs = 900,      -- แตะซ้ำในหน้าต่างนี้ (ms)
    retryMs = 100,       -- เว้นระหว่างการแตะ (ms)
    holdMs = 55,         -- กด F ค้างกี่ ms
    cooldown = 0.35,     -- กัน parry มอนตัวเดิมถี่เกิน (วินาที)
    face = true,         -- หันหน้าหามอนก่อน parry
    facingOnly = false,  -- parry เฉพาะมอนที่หันมาทางเรา
    equipWeapon = false, -- ถ้าถือพิกแอกซ์ ให้สลับอาวุธมา parry แล้วสลับกลับ
    debug = false,       -- พิมพ์ log ใน console
}

-- config รวมไฟล์เดียวกับตัวหลัก (ForgeMineSell_config.json หัวข้อ addons.parry)
Addons.cfg.parry = CFG

local function saveConfig()
    if Addons.save then Addons.save() end
end

local function loadConfig()
    local data = Addons.readSection("parry", "AutoParry_config.json")
    if not data then return end
    for k, v in pairs(data) do
        if CFG[k] ~= nil and type(v) == type(CFG[k]) then
            CFG[k] = v
        end
    end
end

loadConfig()

------------------------------------------------------------
-- 2) state / helpers
------------------------------------------------------------
local alive = true
-- forcedOwners = เจ้าของที่บังคับเปิด parry ชั่วคราว (Boss ใช้ "boss", Raid ใช้ "raid")
-- ไม่แตะ CFG.enabled จึงไม่ถูกเซฟลงไฟล์ และหลายเจ้าของไม่กดทับกัน
local forcedOwners = {}
function Fn.parryActive()
    if CFG.enabled then return true end
    return next(forcedOwners) ~= nil
end
local parryCount = 0
local lastMobName = ""
local lastTap = 0
local updateStatus = function() end
-- ทำงานเฉพาะเมื่อกด Start Farm ใน TheForge แล้วเท่านั้น
local function farmRunning()
    local ms = Addons.ms
    return ms ~= nil and ms.isRunning ~= nil and ms.isRunning() == true
end

local function char()
    return lp.Character
end

local function hrp(): any
    local c = char()
    return c and c:FindFirstChild("HumanoidRootPart")
end

local function humanoid()
    local c = char()
    return c and c:FindFirstChildOfClass("Humanoid")
end

local function playerAlive()
    local hum = humanoid()
    return hum ~= nil and hum.Health > 0
end

local function heldTool()
    local c = char()
    return c and c:FindFirstChildOfClass("Tool")
end

local function isPickaxe(t)
    return t ~= nil and (t.Name == "Pickaxe" or t.Name:lower():find("pickaxe", 1, true) ~= nil)
end

-- potion/consumable ไม่ใช่อาวุธ (กัน parry หยิบขวดมาแกว่งแทนอาวุธ)
local function isPotion(t)
    if not t then return false end
    local n = t.Name:lower()
    if n:find("potion", 1, true) or n:find("elixir", 1, true)
        or n:find("heal", 1, true) or n:find("consumable", 1, true)
        or n:find("ยา", 1, true) then
        return true
    end
    for _, key in ipairs({ "Type", "Kind", "Category", "Class", "ToolType", "ItemType" }) do
        local ok, v = pcall(function() return t:GetAttribute(key) end)
        if ok and type(v) == "string" then
            local lv = v:lower()
            if lv:find("potion", 1, true) or lv:find("heal", 1, true)
                or lv:find("consumable", 1, true) then
                return true
            end
        end
    end
    return false
end

local function heldWeapon()
    local t = heldTool()
    return t ~= nil and not isPickaxe(t) and not isPotion(t)
end


local function findTool(wantPickaxe)
    for _, t in ipairs(Fn.allTools()) do
        if isPickaxe(t) == wantPickaxe and (wantPickaxe or not isPotion(t)) then return t end
    end
    return nil
end


------------------------------------------------------------
-- 3) monster helpers
------------------------------------------------------------

local function isMonster(m)
    if not (m:IsA("Model") or m:IsA("BasePart")) then return false end
    if m.Name == "DPS Dummy" then return false end
    if m:IsA("Model") and Players:GetPlayerFromCharacter(m) then return false end
    local living = workspace:FindFirstChild("Living")
    if living and not m:IsDescendantOf(living) then return false end
    return Fn.monsterAlive(m)
end

-- Status.Attacking อยู่ใต้โมเดลมอน หรือบางตัวอยู่ใต้ Humanoid.Status
function Fn.findAttacking(m)
    local status = m:FindFirstChild("Status")
    local a = status and status:FindFirstChild("Attacking")
    if a and a:IsA("BoolValue") then return a end
    local hum = m:FindFirstChildOfClass("Humanoid")
    local hs = hum and hum:FindFirstChild("Status")
    a = hs and hs:FindFirstChild("Attacking")
    if a and a:IsA("BoolValue") then return a end
    return nil
end

local ATTACK_WORDS = {
    "attack", "slash", "swing", "punch", "kick", "smash", "stab",
    "bite", "cast", "shoot", "heavy", "combo", "strike", "cleave", "slam",
}
local IGNORE_WORDS = {
    "idle", "walk", "run", "death", "die", "stun", "hurt", "react",
    "spawn", "equip", "block", "parry", "dodge", "jump", "fall",
}

function Fn.isAttackAnim(track)
    local name = tostring(track.Name or ""):lower()
    local id = ""
    if track.Animation then
        id = tostring(track.Animation.AnimationId or ""):lower()
    end
    local text = name .. " " .. id
    for _, w in ipairs(IGNORE_WORDS) do
        if text:find(w, 1, true) then return false end
    end
    for _, w in ipairs(ATTACK_WORDS) do
        if text:find(w, 1, true) then return true end
    end
    return false
end

------------------------------------------------------------
-- 4) parry input
------------------------------------------------------------
local parryButton = nil

function Fn.findParryButton()
    local pg = lp:FindFirstChildOfClass("PlayerGui")
    if not pg then return nil end
    for _, d in ipairs(pg:GetDescendants()) do
        if d:IsA("GuiButton") then
            local n = (d.Name .. " " .. tostring(d.Text or "")):lower()
            if n:find("parry", 1, true) or n:find("block", 1, true) or n:find("shield", 1, true) then
                return d
            end
        end
    end
    return nil
end

function Fn.clickParryButton()
    if not parryButton or not parryButton:IsDescendantOf(game) then
        parryButton = Fn.findParryButton()
    end
    if not parryButton then return false end
    if firesignal then
        local ok = pcall(function() firesignal(parryButton.MouseButton1Click) end)
        return ok
    end
    if getconnections then
        local ok = pcall(function()
            for _, c in ipairs(getconnections(parryButton.MouseButton1Click)) do
                (c :: any):Fire()
            end
        end)
        return ok
    end
    return false
end

local blockStartRemote = nil
local blockStopRemote = nil
local blockRemoteAt = 0
local blockHeld = false

function Fn.getBlockRemotes()
    local now = os.clock()
    if (blockStartRemote and blockStopRemote) and now - blockRemoteAt < 5 then
        return blockStartRemote, blockStopRemote
    end
    blockRemoteAt = now
    pcall(function()
        local finder = Addons.findKnitRemote
        blockStartRemote = finder and finder("ToolService", "StartBlock") or nil
        blockStopRemote = finder and finder("ToolService", "StopBlock") or nil
    end)
    return blockStartRemote, blockStopRemote
end

function Fn.invokeBlockRemote(remote)
    if not remote then return false end
    return invokeWithTimeout(remote, 8)
end

function Fn.tapParry()
    local now = os.clock()
    if now - lastTap < 0.06 then return end
    lastTap = now

    -- อย่าไปพิมพ์ F ใส่ช่องค้นหาของเมนู TheForge
    local okFocus, focused = pcall(function() return UserInputService:GetFocusedTextBox() end)
    if okFocus and focused then return end

    local sent = false

    -- วิธีหลัก: เรียก remote บล็อกของเกมตรงๆ (ToolService.RF.StartBlock / StopBlock)
    -- ต้องมีทั้งคู่ ไม่งั้นบล็อกค้าง
    local startB, stopB = Fn.getBlockRemotes()
    if startB and stopB then
        sent = Fn.invokeBlockRemote(startB)
        if sent then
            blockHeld = true
            task.delay(CFG.holdMs / 1000, function()
                Fn.invokeBlockRemote(stopB)
                blockHeld = false
            end)
        end
    end

    -- วิธีสำรอง: แตะปุ่ม F
    if not sent and VIM then
        sent = pcall(function()
            VIM:SendKeyEvent(true, Enum.KeyCode.F, false, game)
        end)
        if sent then
            task.delay(CFG.holdMs / 1000, function()
                pcall(function()
                    VIM:SendKeyEvent(false, Enum.KeyCode.F, false, game)
                end)
            end)
        end
    end

    if not sent and type(keypress) == "function" then
        local fKey = Enum.KeyCode.F.Value -- executor keypress/keyrelease ต้องใช้ตัวเลข
        sent = pcall(keypress, fKey)
        if sent and type(keyrelease) == "function" then
            task.delay(CFG.holdMs / 1000, function()
                pcall(keyrelease, fKey)
            end)
        end
    end

    if not sent then
        sent = Fn.clickParryButton()
    end

    if sent then
        parryCount = parryCount + 1
        updateStatus()
    end
end

------------------------------------------------------------
-- 5) face the attacker
------------------------------------------------------------
local faceTarget = nil
local faceUntil = 0

function Fn.faceMonster(m)
    if not CFG.face then return end
    local part = Fn.monsterPart(m)
    if not part then return end
    faceTarget = part
    faceUntil = os.clock() + 1.2
end

local faceConn = RunService.Heartbeat:Connect(function()
    if os.clock() > faceUntil or not faceTarget then return end
    local root = hrp()
    if not root or not faceTarget.Parent then return end
    local ms = Addons.ms
    if ms and ms.faceTo then
        ms.faceTo(faceTarget.Position)
        return
    end
    local p = root.Position
    local t = faceTarget.Position
    local flat = Vector3.new(t.X, p.Y, t.Z)
    if (flat - p).Magnitude > 0.1 then
        root.CFrame = CFrame.lookAt(p, flat)
    end
end)

------------------------------------------------------------
-- 6) attack -> parry
------------------------------------------------------------
local lastByMob = setmetatable({}, { __mode = "k" })

function Fn.onAttack(m, animName)
    if not alive or not Fn.parryActive() or not farmRunning() then return end
    if not playerAlive() or not Fn.monsterAlive(m) then return end

    local root = hrp()
    local part = Fn.monsterPart(m)
    if not root or not part then return end

    local dist = (part.Position - root.Position).Magnitude
    if dist > CFG.range then return end

    if CFG.facingOnly then
        local toUs = (root.Position - part.Position).Unit
        if part.CFrame.LookVector:Dot(toUs) < 0.1 then return end
    end

    if not heldWeapon() and not CFG.equipWeapon then
        if CFG.debug then print("[AutoParry] no weapon in hand -> skip") end
        return
    end

    local now = os.clock()
    if now - (lastByMob[m] or 0) < CFG.cooldown then return end
    lastByMob[m] = now
    lastMobName = m.Name

    if CFG.debug then
        print(string.format(
            "[AutoParry] attack mob=%s dist=%.1f anim=%s",
            tostring(m.Name), dist, tostring(animName or "")
        ))
    end

    task.spawn(function()
        local original = heldTool()
        local hadPickaxe = isPickaxe(original)

        -- ต้องตั้งก่อน equipTool (ซึ่ง yield) ไม่งั้น main loop แย่งหยิบพิกแอกซ์กลับระหว่างรอ
        if hadPickaxe then Addons.toolSwapUntil = os.clock() + (CFG.windowMs + 350) / 1000 end

        if not heldWeapon() then
            local weapon = findTool(false)
            if not weapon or not Fn.equipTool(weapon) then
                if hadPickaxe then Addons.toolSwapUntil = os.clock() + 0.2 end
                if CFG.debug then print("[AutoParry] cannot equip weapon -> skip") end
                return
            end
        end

        Fn.faceMonster(m)

        local retry = math.max(40, CFG.retryMs)
        -- เริ่มแตะก่อน delay หนึ่งจังหวะ กันกรณีมอนตีเร็วกว่าที่ตั้งไว้
        local first = math.max(0, CFG.delayMs - retry)
        -- ถ้า delay ยาวเกินหน้าต่าง ให้เลื่อนแตะแรกกลับมาอยู่ในหน้าต่าง (ไม่แตะหลังพ้น window)
        if first > CFG.windowMs then first = math.max(0, CFG.windowMs - retry) end
        local taps = math.max(1, math.floor(math.max(0, CFG.windowMs - first) / retry) + 1)
        for i = 0, taps - 1 do
            local wait = (first + i * retry) / 1000
            task.delay(wait, function()
                if not alive or not Fn.parryActive() or not farmRunning() then return end
                if not playerAlive() or not Fn.monsterAlive(m) then return end
                if not heldWeapon() then return end

                local r = hrp()
                local p = Fn.monsterPart(m)
                if not r or not p then return end
                if (p.Position - r.Position).Magnitude > CFG.range + 4 then return end

                Fn.faceMonster(m)
                Fn.tapParry()
            end)
        end

        if hadPickaxe then
            task.delay((CFG.windowMs + 350) / 1000, function()
                if not alive then return end
                if heldWeapon() then
                    local pick = findTool(true)
                    if pick then Fn.equipTool(pick) end
                end
            end)
        end
    end)
end

------------------------------------------------------------
-- 7) watch monsters
------------------------------------------------------------
local watched = {}
local conns = {}
local watchState = setmetatable({}, { __mode = "k" })
local attackState = setmetatable({}, { __mode = "k" })

function Fn.watch(m)
    if watched[m] then
        -- มอนตัวเดิมอาจมี Animator/Attacking โผล่มาทีหลัง: ผูก signal ที่ยังขาด
        local st = watchState[m]
        if st then
            if not st.attackingConn then
                local a = Fn.findAttacking(m)
                if a then
                    st.attackingConn = a:GetPropertyChangedSignal("Value"):Connect(function()
                        if a.Value then Fn.onAttack(m, "Attacking") end
                    end)
                    table.insert(conns[m], st.attackingConn)
                end
            end
            if not st.animConn then
                local hum = m:FindFirstChildOfClass("Humanoid")
                local animator = hum and hum:FindFirstChildOfClass("Animator")
                if animator then
                    st.animConn = animator.AnimationPlayed:Connect(function(track)
                        if Fn.isAttackAnim(track) then
                            Fn.onAttack(m, track.Name)
                        elseif CFG.debug then
                            local id = track.Animation and track.Animation.AnimationId or ""
                            print(string.format(
                                "[AutoParry] anim mob=%s name=%s id=%s",
                                tostring(m.Name), tostring(track.Name), tostring(id)
                            ))
                        end
                    end)
                    table.insert(conns[m], st.animConn)
                end
            end
        end
        return
    end
    watched[m] = true
    local list = {}
    conns[m] = list
    watchState[m] = { attackingConn = nil, animConn = nil }

    local a = Fn.findAttacking(m)
    if a then
        local st = watchState[m]
        st.attackingConn = a:GetPropertyChangedSignal("Value"):Connect(function()
            if a.Value then Fn.onAttack(m, "Attacking") end
        end)
        table.insert(list, st.attackingConn)
    end

    local hum = m:FindFirstChildOfClass("Humanoid")
    local animator = hum and hum:FindFirstChildOfClass("Animator")
    if animator then
        local st = watchState[m]
        st.animConn = animator.AnimationPlayed:Connect(function(track)
            if Fn.isAttackAnim(track) then
                Fn.onAttack(m, track.Name)
            elseif CFG.debug then
                local id = track.Animation and track.Animation.AnimationId or ""
                print(string.format(
                    "[AutoParry] anim mob=%s name=%s id=%s",
                    tostring(m.Name), tostring(track.Name), tostring(id)
                ))
            end
        end)
        table.insert(list, st.animConn)
    end
end

function Fn.unwatch(m)
    local list = conns[m]
    if list then
        for _, c in ipairs(list) do
            pcall(function() c:Disconnect() end)
        end
    end
    conns[m] = nil
    watchState[m] = nil
    watched[m] = nil
end

local function scan()
    local living = workspace:FindFirstChild("Living")
    if not living then return end

    for _, m in ipairs(living:GetChildren()) do
        if isMonster(m) then
            Fn.watch(m)
            local a = Fn.findAttacking(m)
            local isAttacking = a ~= nil and a.Value == true
            if isAttacking and not attackState[m] then
                if heldWeapon() or CFG.equipWeapon then
                    Fn.onAttack(m, "Attacking")
                    attackState[m] = true
                end
            elseif not isAttacking then
                attackState[m] = false
            end
        end
    end

    for m in pairs(watched) do
        if not m:IsDescendantOf(workspace) then
            Fn.unwatch(m)
            attackState[m] = nil
        end
    end
end

task.spawn(function()
    while alive do
        if Fn.parryActive() and farmRunning() then
            local ok, err = pcall(scan)
            if not ok and CFG.debug then
                print("[AutoParry] scan error: " .. tostring(err))
            end
        end
        task.wait(0.1)
    end
end)

-- เกมสร้าง Attachment ชื่อ ParryWindow ตอนที่การโจมตี parry ได้ (จาก ParryIndicator)
-- ถ้าเห็น ให้แตะ parry ทันที
local parryWindowConn = workspace.DescendantAdded:Connect(function(d)
    if not alive or not Fn.parryActive() or not farmRunning() then return end
    if d.Name ~= "ParryWindow" then return end
    task.delay(0.02, function()
        if not alive or not Fn.parryActive() or not farmRunning() then return end
        if not playerAlive() then return end
        if not heldWeapon() then
            if not CFG.equipWeapon then return end
            local weapon = findTool(false)
            if not weapon then return end
            -- ตั้งก่อน equipTool (yield): กัน main loop แย่งหยิบที่ขุดระหว่างสลับมือ
            Addons.toolSwapUntil = os.clock() + (CFG.windowMs + 350) / 1000
            if not Fn.equipTool(weapon) then return end
            Fn.tapParry()
            task.delay((CFG.windowMs + 350) / 1000, function()
                if not alive then return end
                if heldWeapon() then
                    local pick = findTool(true)
                    if pick then Fn.equipTool(pick) end
                end
            end)
            return
        end
        Fn.tapParry()
    end)
end)

------------------------------------------------------------
-- 9) hotkey / shutdown
------------------------------------------------------------
local function syncUI()
    local ms = Addons.ms
    if ms and ms.refreshUI then pcall(ms.refreshUI) end
end

local keyConn = UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed or not alive then return end
    if input.KeyCode == Enum.KeyCode.P then
        CFG.enabled = not CFG.enabled
        saveConfig()
        syncUI()
    end
end)

Addons.parry = {
    stop = function()
        alive = false
        -- ปล่อยบล็อกที่ค้างอยู่ก่อนปิด
        if blockHeld then
            local _, stopB = Fn.getBlockRemotes()
            if stopB then Fn.invokeBlockRemote(stopB) end
            blockHeld = false
        end
        if faceConn then faceConn:Disconnect() end
        if parryWindowConn then parryWindowConn:Disconnect() end
        if keyConn then keyConn:Disconnect() end
        for m in pairs(watched) do
            Fn.unwatch(m)
        end
    end,
    -- ค่าที่ผู้ใช้ตั้งเอง (ไม่รวมที่ Boss บังคับเปิด)
    getEnabled = function()
        return CFG.enabled
    end,
    setEnabled = function(v)
        CFG.enabled = v and true or false
        saveConfig()
        syncUI()
    end,
    -- บังคับเปิด/ปิด parry ชั่วคราว (owner = "boss" / "raid") ไม่เซฟ ไม่เปลี่ยนค่าที่ผู้ใช้ตั้ง
    -- หลายเจ้าของใช้ร่วมกันได้: ปิดของตัวเองแล้วยังเปิดอยู่ถ้าเจ้าของอื่นยังต้องใช้
    setForced = function(v, owner)
        owner = owner or "default"
        if v then forcedOwners[owner] = true else forcedOwners[owner] = nil end
    end,
    isForcedBy = function(owner)
        return forcedOwners[owner or "default"] == true
    end,
    getDelay = function()
        return CFG.delayMs
    end,
    setDelay = function(v)
        CFG.delayMs = math.clamp(tonumber(v) or CFG.delayMs, 0, 2000)
        saveConfig()
        syncUI()
    end,
    getStatus = function()
        return Fn.parryActive() and ("Parry: " .. tostring(parryCount)) or "ปิด / off"
    end,
}
task.defer(syncUI)

end)()

-- ============================================================
Boot.advance(82)
-- 2) AUTO BOSS
-- ============================================================

;(function()
--[[
  The Forge | Auto Boss (addon)
  ใช้ร่วมกับ TheForge.lua และ AutoParry.lua
  Use together with TheForge.lua and AutoParry.lua

  ทำอะไร:
    - รองรับ 3 บอส: Skeleton King (เกาะ 2), Golem (เกาะ 3), Asura's Incarnate (เกาะ 4)
    - ถ้าตัวละครยังอยู่ผิดเกาะ จะย้ายเกาะให้เองผ่านประตูวาร์ป (PortalTool + TeleportToIsland)
      แล้วสั่งให้สคริปต์รันต่อหลังย้ายเกาะด้วย queue_on_teleport (ต้องใส่ลิงก์สคริปต์ในช่องลิงก์ก่อน)
    - ไปจุดสร้างห้องตามวิธีที่เลือกใน UI (travelMode): "waypoint" วาร์ปไป RuinedCave / The Peak / Asura's Temple ก่อนแล้วบินต่อถึงประตู
      หรือ "tween" บินตรงไปจุดสร้างห้องอย่างเดียว (จุด waypoint ไม่ได้อยู่ตรงประตู তাইต้องบินต่อ)
    - CreateParty(ชื่อบอส) -> SetTier(1-4) -> Activate
    - รอวาร์ปเข้าห้อง 1-2 วิ โดยไม่ lock ตัวละคร
    - Skeleton King: ถ้ามีเสาโล่ (workspace.Rocks.BossShields) ให้ถือพิกแอกซ์ไปขุดก่อน (ใช้วิธีตีเดียวกับขุดหิน)
    - ขุดเสาหมดแล้ว ถืออาวุธไปตีบอสใน workspace.Living (เช่น Skeleton King62 / Golem69 / Asura's Incarnate53)
      ใช้วิธีเดียวกับตีมอน: ยึดจุด hitbox (part ชื่อ Hitbox ถ้ามี) + ด้านที่ตี + offset X/Y/Z จากค่าตั้งร่วม
    - ถ้าเจอข้อความ "You already fought the boss." ใน Notifications ถือว่าติด cooldown
      ระหว่างรอ cooldown จะคืนการทำงานให้ farm rock / farm monster ของ TheForge ต่อ
    - ตอนตีบอสถืออาวุธ (ไม่ถือ potion) และกดสกิล Z/X
    - เปิด/ปิดด้วยการ์ด หรือปุ่ม B

  จุดของเกมที่ใช้ (ตามไฟล์บันทึก):
    - Skeleton King: waypoint "RuinedCave", จุดสร้างห้อง Workspace.Proximity.CreatePartySkeleton
    - Golem: waypoint "The Peak", จุดสร้างห้อง Workspace.Proximity.CreateParty.Golem
    - Asura's Incarnate: waypoint "Asura's Temple", จุดสร้างห้อง Workspace.Proximity.CreateParty["Asura's Incarnate"]
    - ค่า tier: 1 = normal, 2 = epic, 3 = legendary, 4 = mythic
]]

if not game:IsLoaded() then game.Loaded:Wait() end

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")
local lp = Players.LocalPlayer

------------------------------------------------------------
-- 1) CONFIG
------------------------------------------------------------
local CFG = {
    enabled = false,       -- เปิด auto boss (ไม่บันทึกข้าม session)
    bossName = "Skeleton King", -- บอสที่กำลังทำอยู่/เป้าถัดไป ต้องเป็นตัวที่อยู่ใน bossList
    bossList = {},         -- บอสที่เลือกให้วน (ว่าง = ใช้ bossName ตัวเดียวจาก config เก่า)
    asuraTier = 3,
    golemTier = 1,
    tier = 1,              -- 1 normal, 2 epic, 3 legendary, 4 mythic (ของ Skeleton King)
    flySpeed = 90,         -- ความเร็วบินไปจุดสร้างห้อง (studs/วิ)
    cooldownWaitSec = 600, -- รอบเกิดบอสตามเวลาจริง (600 = ทุก 10 นาที)
    cooldownUntil = 0,     -- ช่องเก่า (ก่อน v0.7.22) ใช้ย้ายค่าเข้า cooldownUntilBy ตอนโหลด
    cooldownUntilBy = {},  -- เวลาจริง (os.time) ที่จะลองบอสอีกครั้ง แยกตามชื่อบอส เก็บข้าม session
    travelMode = "waypoint", -- วิธีไปจุดสร้างห้อง: "waypoint" วาร์ปอย่างเดียว / "tween" บินอย่างเดียว
    fightTimeout = 180,    -- สู้ต่อรอบได้ไม่เกินกี่วิ
    swingDelay = 0.28,     -- ระยะห่างระหว่างการขุด/ตี (วิ)
    forceParry = true,     -- เปิด AutoParry ให้เองตอนสู้บอส
    failLimit = 3,         -- รอบบอสล้มติดกันกี่ครั้ง แล้วพักบอสให้ farm ทำงานต่อ
    failPauseSec = 180,    -- พักบอสครั้งแรกกี่วิ (ล้มซ้ำจะพักนานขึ้นเท่าตัว สูงสุด 1800)
    testCooldown = false,  -- ค่า default ปิด: probe จะสร้าง/ออกปาร์ตี้จริง ควรเปิดเองเมื่อ debug เท่านั้น โหมดทดสอบ: ตอนติด cooldown ลอง CreateParty จากที่ไกลประตูแล้วพิมพ์ผล + Leave
    resumeBoss = false,    -- ธงชั่วคราว: ย้ายเกาะแล้วให้เปิด Auto Boss ต่อทันที (ล้างทิ้งหลังอ่าน)
    resumeFarm = false,    -- ธงชั่วคราว: ย้ายเกาะแล้วให้กด Start Farm ต่อทันที (ล้างทิ้งหลังอ่าน)
    debug = false,         -- พิมพ์ log ใน console
}

-- ข้อมูลบอสแต่ละตัว: เกาะที่ต้องอยู่, ชื่อ waypoint, ช่องเก็บ tier, ต้องขุดเสาโล่ไหม
local BOSSES = {
    ["Skeleton King"] = { island = 2, waypoint = "RuinedCave", tierKey = "tier", usesShield = true },
    ["Golem"] = { island = 3, waypoint = "The Peak", tierKey = "golemTier", usesShield = false },
    ["Asura's Incarnate"] = { island = 4, waypoint = "Asura's Temple", tierKey = "asuraTier", usesShield = false },
}

function Fn.bossDef()
    return BOSSES[CFG.bossName] or BOSSES["Skeleton King"]
end

-- ลำดับวนบอสเรียงตามเกาะ (2 -> 3 -> 4)
local BOSS_ORDER = { "Skeleton King", "Golem", "Asura's Incarnate" }

-- คัดรายชื่อบอสที่เลือกให้เหลือเฉพาะชื่อที่รู้จัก ไม่ซ้ำ และเรียงตาม BOSS_ORDER
function Fn.normalizeBossList(list)
    local has = {}
    if type(list) == "table" then
        for _, v in ipairs(list) do
            if BOSSES[v] then has[v] = true end
        end
    end
    local out = {}
    for _, name in ipairs(BOSS_ORDER) do
        if has[name] then out[#out + 1] = name end
    end
    return out
end

-- config รวมไฟล์เดียวกับตัวหลัก (ForgeMineSell_config.json หัวข้อ addons.boss)
Addons.cfg.boss = CFG

local function saveConfig()
    if Addons.save then Addons.save() end
end

local function loadConfig()
    local data = Addons.readSection("boss", "AutoBoss_config.json")
    if not data then return end
    for k, v in pairs(data) do
        if k ~= "enabled" and CFG[k] ~= nil and type(v) == type(CFG[k]) then
            CFG[k] = v
        end
    end
end

loadConfig()
if not BOSSES[CFG.bossName] then CFG.bossName = "Skeleton King" end
CFG.asuraTier = math.clamp(math.floor(tonumber(CFG.asuraTier) or 3), 1, 4)
CFG.golemTier = math.clamp(math.floor(tonumber(CFG.golemTier) or 1), 1, 4)
CFG.tier = math.clamp(math.floor(tonumber(CFG.tier) or 1), 1, 4)
CFG.flySpeed = math.clamp(tonumber(CFG.flySpeed) or 90, 20, 300)
CFG.cooldownWaitSec = math.clamp(math.floor(tonumber(CFG.cooldownWaitSec) or 600), 600, 3600)
CFG.cooldownUntil = math.max(0, math.floor(tonumber(CFG.cooldownUntil) or 0))
CFG.fightTimeout = math.clamp(math.floor(tonumber(CFG.fightTimeout) or 180), 10, 1800)
CFG.swingDelay = math.clamp(tonumber(CFG.swingDelay) or 0.28, 0.1, 2)
if CFG.travelMode ~= "waypoint" and CFG.travelMode ~= "tween" then CFG.travelMode = "waypoint" end

-- config เก่า (ก่อน v0.7.22) เก็บบอสได้ตัวเดียวและ cooldown ตัวเดียว -> แปลงเป็นลิสต์ + cooldown แยกตามบอส
local needMigrate = false
if type(CFG.cooldownUntilBy) ~= "table" then
    CFG.cooldownUntilBy = {}
    needMigrate = true
end
for _, name in ipairs(BOSS_ORDER) do
    local v = math.max(0, math.floor(tonumber(CFG.cooldownUntilBy[name]) or 0))
    CFG.cooldownUntilBy[name] = v
end
if CFG.cooldownUntil > 0 then
    local prev = CFG.cooldownUntilBy[CFG.bossName] or 0
    if prev < CFG.cooldownUntil then CFG.cooldownUntilBy[CFG.bossName] = CFG.cooldownUntil end
    CFG.cooldownUntil = 0
    needMigrate = true
end
CFG.bossList = Fn.normalizeBossList(CFG.bossList)
if #CFG.bossList == 0 then
    CFG.bossList = { CFG.bossName }
    needMigrate = true
end
local bossInList = false
for _, n in ipairs(CFG.bossList) do
    if n == CFG.bossName then bossInList = true end
end
if not bossInList then
    CFG.bossName = CFG.bossList[1]
    needMigrate = true
end
if needMigrate then saveConfig() end

-- ธงรันต่อหลังย้ายเกาะ: อ่านแล้วล้างทิ้งทันที กันค้างเปิดเองในรอบถัดไป
local resumeBoss = CFG.resumeBoss == true
local resumeFarm = CFG.resumeFarm == true
if resumeBoss or resumeFarm then
    CFG.resumeBoss, CFG.resumeFarm = false, false
    saveConfig()
end

------------------------------------------------------------
-- 2) state / helpers
------------------------------------------------------------
local alive = true
-- ทำงานเฉพาะเมื่อกด Start Farm ใน TheForge แล้วเท่านั้น
local function farmRunning()
    local ms = Addons.ms
    return ms ~= nil and ms.isRunning ~= nil and ms.isRunning() == true
end
-- ข้อความสถานะผ่านระบบภาษา TH/EN (key อยู่ใน TEXT) ถ้าไม่พบให้ใช้ชื่อ key ไว้ก่อน
local function T(key, ...)
    local ms = Addons.ms
    local s = nil
    if ms and ms.getText then
        local ok, v = pcall(ms.getText, key)
        if ok and type(v) == "string" then s = v end
    end
    if type(s) ~= "string" then s = tostring(key) end
    if select("#", ...) > 0 then
        local okF, out = pcall(string.format, s, ...)
        if okF then return out end
    end
    return s
end

local statusText = T("bossReady")
local updateStatus = function() end

local function setStatus(s)
    statusText = s
    if CFG.debug then print("[AutoBoss] " .. tostring(s)) end
    local ms = Addons.ms
    if ms and ms.setStatus then pcall(ms.setStatus, s) end
    updateStatus()
end

-- cooldown / การพักหลังล้ม แยกตามบอส (แต่ละบอสมีเวลาของตัวเอง)
function Fn.bossCooldownUntil(name)
    local t = CFG.cooldownUntilBy and CFG.cooldownUntilBy[name]
    return type(t) == "number" and t or 0
end

local failStates = {}
function Fn.failState(name)
    local s = failStates[name]
    if not s then
        s = { streak = 0, pauses = 0, pausedUntil = 0 }
        failStates[name] = s
    end
    return s
end
-- ไม่ส่งชื่อ = ล้างค่าล้มของทุกบอส
function Fn.resetFail(name)
    if name then
        failStates[name] = { streak = 0, pauses = 0, pausedUntil = 0 }
    else
        failStates = {}
    end
end
-- บอสชื่อนี้พร้อมลุยไหม ณ เวลาที่ส่งเข้ามา (ไม่ติด cooldown และไม่ได้ถูกพักเพราะล้ม)
function Fn.bossReadyAt(name, now)
    local untilT = tonumber(CFG.cooldownUntilBy[name]) or 0
    local s = failStates[name]
    local pausedUntil = s and s.pausedUntil or 0
    return now >= untilT and now >= pausedUntil
end
-- บอสตัวถัดไปในลิสต์หลังจบรอบ (ดูจากบอสที่เพิ่งทำ)
function Fn.nextBossName(cur)
    local list = CFG.bossList
    if #list == 0 then return cur end
    for i, n in ipairs(list) do
        if n == cur then return list[(i % #list) + 1] end
    end
    return list[1]
end
-- หาเป้าที่จะทำต่อ: เริ่มเช็คจากบอสที่ค้างอยู่ก่อน แล้ววนตามลิสต์ ตัวไหนพร้อมคืนตัวนั้น
function Fn.pickBoss()
    local now = os.time()
    local list = CFG.bossList
    if #list == 0 then
        if Fn.bossReadyAt(CFG.bossName, now) then return CFG.bossName end
        return nil
    end
    local startIdx = 1
    for i, n in ipairs(list) do
        if n == CFG.bossName then startIdx = i; break end
    end
    for step = 0, #list - 1 do
        local name = list[((startIdx - 1 + step) % #list) + 1]
        if Fn.bossReadyAt(name, now) then return name end
    end
    return nil
end

local function char()
    return lp.Character
end

local function hrp(): any
    local c = char()
    return c and c:FindFirstChild("HumanoidRootPart")
end

local function humanoid()
    local c = char()
    return c and c:FindFirstChildOfClass("Humanoid")
end

local function playerAlive()
    local hum = humanoid()
    return hum ~= nil and hum.Health > 0
end

local function heldTool()
    local c = char()
    return c and c:FindFirstChildOfClass("Tool")
end

local function isPickaxe(t)
    return t ~= nil and (t.Name == "Pickaxe" or t.Name:lower():find("pickaxe", 1, true) ~= nil)
end

local function isPotion(t)
    if not t then return false end
    local n = t.Name:lower()
    if n:find("potion", 1, true) or n:find("elixir", 1, true)
        or n:find("heal", 1, true) or n:find("consumable", 1, true)
        or n:find("ยา", 1, true) then
        return true
    end
    for _, key in ipairs({ "Type", "Kind", "Category", "Class", "ToolType", "ItemType" }) do
        local ok, v = pcall(function() return t:GetAttribute(key) end)
        if ok and type(v) == "string" then
            local lv = v:lower()
            if lv:find("potion", 1, true) or lv:find("heal", 1, true)
                or lv:find("consumable", 1, true) then
                return true
            end
        end
    end
    return false
end

local function heldWeapon()
    local t = heldTool()
    return t ~= nil and not isPickaxe(t) and not isPotion(t)
end


local function findTool(wantPickaxe)
    for _, t in ipairs(Fn.allTools()) do
        if isPickaxe(t) == wantPickaxe then
            if wantPickaxe or not isPotion(t) then return t end
        end
    end
    return nil
end


function Fn.equipKind(wantPickaxe)
    if wantPickaxe and isPickaxe(heldTool()) then return true end
    if not wantPickaxe and heldWeapon() then return true end
    local t = findTool(wantPickaxe)
    if not t then return false end
    return Fn.equipTool(t)
end

------------------------------------------------------------
-- 3) Knit remotes
------------------------------------------------------------
local function getKnitRF(serviceName, rfName)
    return Addons.findKnitRemote(serviceName, rfName)
end

function Fn.getKnitRE(serviceName, eventName)
    return Addons.findKnitRemote(serviceName, eventName)
end

function Fn.callRemote(remote, ...)
    if not remote then return false, "no remote" end
    return invokeWithTimeout(remote, 8, ...)
end

function Fn.partyAccepted(res)
    return res == true or (type(res) == "table" and res[1] == true)
end

-- remote สำเร็จแบบไม่ error แต่ผลลัพธ์บอกว่าล้มเหลว (false / {success=false} / {ok=false})
function Fn.isFailResult(res)
    if res == false then return true end
    if type(res) == "table" and (res.success == false or res.ok == false) then return true end
    return false
end

------------------------------------------------------------
-- 4) boss / gate / shield helpers
------------------------------------------------------------
local function partOf(obj)
    if not obj then return nil end
    if obj:IsA("BasePart") then return obj end
    if obj:IsA("Model") and obj.PrimaryPart then return obj.PrimaryPart end
    return obj:FindFirstChildWhichIsA("BasePart", true)
end

-- จุดสร้างห้องบอสแต่ละตัว (ตามไฟล์บันทึกของเกม) ถ้าไม่เจอจุดหลักจะลองจุดสำรองจากโค้ดรุ่นก่อน
function Fn.bossGate()
    local prox = workspace:FindFirstChild("Proximity")
    if CFG.bossName == "Golem" then
        -- เกาะ 3: Workspace.Proximity.CreateParty.Golem
        local cp = prox and prox:FindFirstChild("CreateParty")
        local g = cp and cp:FindFirstChild("Golem")
        return g and partOf(g) or nil
    elseif CFG.bossName == "Asura's Incarnate" then
        -- เกาะ 4: Workspace.Proximity.CreateParty["Asura's Incarnate"]
        local cp = prox and prox:FindFirstChild("CreateParty")
        if not cp then return nil end
        local g = cp:FindFirstChild("Asura's Incarnate")
        if g then
            local p = partOf(g)
            if p then return p end
        end
        -- จุดสำรอง: ประตูเดิม Workspace.Proximity.CreateParty.Gate.bossDoor
        local gate = cp:FindFirstChild("Gate")
        local door = gate and gate:FindFirstChild("bossDoor")
        if door then
            local p = partOf(door)
            if p then return p end
        end
        return partOf(cp)
    else
        -- เกาะ 2 (Skeleton King): Workspace.Proximity.CreatePartySkeleton
        local g = prox and prox:FindFirstChild("CreatePartySkeleton")
        if g then
            local p = partOf(g)
            if p then return p end
        end
        -- จุดสำรองจากโค้ดรุ่นก่อน: Workspace["Boss Gate"].Model.d2o2ore2
        local gate = workspace:FindFirstChild("Boss Gate")
        if not gate then return nil end
        local model = gate:FindFirstChild("Model")
        local target = model and model:FindFirstChild("d2o2ore2", true) or gate:FindFirstChild("d2o2ore2", true)
        if target then
            local p = partOf(target)
            if p then return p end
        end
        if gate:IsA("BasePart") then return gate end
        return partOf(gate)
    end
end

function Fn.isBossModel(m)
    if not (m:IsA("Model") or m:IsA("BasePart")) then return false end
    if not m:IsDescendantOf(workspace) then return false end
    local living = workspace:FindFirstChild("Living")
    if living and not m:IsDescendantOf(living) then return false end
    local want = CFG.bossName
    local name = m.Name
    if name ~= want and name:sub(1, #want) ~= want then return false end
    local hum = m:FindFirstChildOfClass("Humanoid")
    if hum and hum.Health <= 0 then return false end
    return partOf(m) ~= nil
end

function Fn.findBoss()
    local living = workspace:FindFirstChild("Living")
    if not living then return nil end
    for _, m in ipairs(living:GetChildren()) do
        if Fn.isBossModel(m) then return m end
    end
    for _, m in ipairs(living:GetDescendants()) do
        if Fn.isBossModel(m) then return m end
    end
    return nil
end

function Fn.bossPart(boss)
    if not boss or not boss.Parent then return nil end
    local lower = boss:FindFirstChild("LowerTorso", true)
    if lower and lower:IsA("BasePart") then return lower end
    local root = boss:FindFirstChild("HumanoidRootPart", true)
    if root and root:IsA("BasePart") then return root end
    return partOf(boss)
end

-- จุดยึดตีบอส: ใช้ part hitbox ของบอสก่อน (แบบเดียวกับหินที่มี Hitbox) ถ้าไม่มีใช้จุดตัวบอสเดิม
function Fn.bossHitbox(boss)
    if not boss or not boss.Parent then return nil end
    local hit = boss:FindFirstChild("Hitbox", true)
    if hit and hit:IsA("BasePart") then return hit end
    return Fn.bossPart(boss)
end

function Fn.shieldFolder()
    local rocks = workspace:FindFirstChild("Rocks")
    return rocks and rocks:FindFirstChild("BossShields")
end

function Fn.readHpValue(v)
    if type(v) == "number" then return v end
    if type(v) == "string" then
        local cleaned = v:gsub(",", "")
        local n = tonumber(cleaned:match("%-?%d+%.?%d*"))
        if n then return n end
    end
    return nil
end

function Fn.healthFromObject(obj, take)
    if not obj then return end
    for _, key in ipairs({ "Health", "HP", "CurrentHealth", "health", "hp" }) do
        local ok, v = pcall(function() return obj:GetAttribute(key) end)
        if ok then take(Fn.readHpValue(v)) end
    end
    if obj:IsA("Humanoid") then take(obj.Health) end
    if obj:IsA("ValueBase") then
        local n = obj.Name
        if n == "Health" or n == "HP" or n == "CurrentHealth" or n == "rockHP" then
            take(Fn.readHpValue(obj.Value))
        end
    end
    if obj:IsA("TextLabel") or obj:IsA("TextBox") then
        local n = obj.Name
        if n == "rockHP" or n == "HP" or n == "Health" then
            local ok, t = pcall(function() return obj.Text end)
            if ok then take(Fn.readHpValue(t)) end
        end
    end
end

-- อ่านเลือด totem/เสาโล่จากทุกที่ที่เกมเก็บ (attribute, Humanoid, Value, ข้อความ rockHP)
function Fn.readShieldHealth(part)
    local best = nil
    local function take(v)
        v = tonumber(v)
        if v and (best == nil or v < best) then best = v end
    end
    local folder = Fn.shieldFolder()
    local root = part
    local depth = 0
    while root and root.Parent and root.Parent ~= folder and root.Parent ~= workspace and depth < 4 do
        root = root.Parent
        depth = depth + 1
    end
    Fn.healthFromObject(part, take)
    if root and root ~= part then Fn.healthFromObject(root, take) end
    local seen = {}
    for _, anc in ipairs({ part, root }) do
        if anc and not seen[anc] then
            seen[anc] = true
            for _, d in ipairs(anc:GetDescendants()) do
                Fn.healthFromObject(d, take)
            end
        end
    end
    return best
end

function Fn.looksBroken(part)
    if not part or not part.Parent then return true end
    if part.Transparency >= 0.9 then return true end
    local okB, isB = pcall(function() return part:GetAttribute("Broken") end)
    local okD, isD = pcall(function() return part:GetAttribute("Dead") end)
    if (okB and isB == true) or (okD and isD == true) then return true end
    local h = Fn.readShieldHealth(part)
    if type(h) == "number" and h <= 0 then return true end
    for _, d in ipairs(part:GetDescendants()) do
        if d:IsA("Humanoid") and d.Health <= 0 then return true end
        if d:IsA("BoolValue") and (d.Name == "Broken" or d.Name == "Dead") and d.Value then return true end
    end
    return false
end

function Fn.isShieldPart(part, folder)
    local n = part.Name:lower()
    if n:find("shield", 1, true) then return true end
    local anc = part.Parent
    local depth = 0
    while anc and anc ~= folder and depth < 4 do
        if anc.Name:lower():find("shield", 1, true) then return true end
        anc = anc.Parent
        depth = depth + 1
    end
    return false
end

function Fn.findShieldParts()
    local folder = Fn.shieldFolder()
    if not folder or not folder:IsDescendantOf(workspace) then return {} end

    local named = {}
    local anyNamed = false
    for _, d in ipairs(folder:GetDescendants()) do
        if d:IsA("BasePart") and Fn.isShieldPart(d, folder) then
            anyNamed = true
            if not Fn.looksBroken(d) then table.insert(named, d) end
        end
    end
    if anyNamed then return named end

    -- ไม่มีชื่อ Shield ให้ใช้ทุกส่วนที่ยังไม่แตกในโฟลเดอร์
    local list = {}
    for _, d in ipairs(folder:GetDescendants()) do
        if d:IsA("BasePart") and not Fn.looksBroken(d)
            and d.Name:lower() ~= "spawnlocation" then
            table.insert(list, d)
        end
    end
    return list
end

function Fn.nearestShield(pos)
    local best, bestD = nil, math.huge
    for _, p in ipairs(Fn.findShieldParts()) do
        if p and p.Parent then
            local d = (p.Position - pos).Magnitude
            if d < bestD then
                best = p
                bestD = d
            end
        end
    end
    return best
end

------------------------------------------------------------
-- 5) movement / facing
------------------------------------------------------------

-- true ตั้งแต่ AutoBoss เริ่มสร้างห้อง/วาร์ป/สู้บอส จนจบรอบ (รวมรอวาร์ปกลับ)
-- ระหว่างนี้ AutoComet ต้องหยุดรอ ไม่แย่ง tween และไม่ทำให้ AutoBoss ยกเลิกการสู้
local bossCycleActive = false

local cometCheckAt, cometCheckVal = -math.huge, false
function Fn.cometActive()
    if bossCycleActive then return false end
    -- flyTo เรียกฟังก์ชันนี้ทุกเฟรม: จำผลไว้ 0.3 วิ กันไล่หา comet ทั้งแผนที่ทุกเฟรม
    local now = os.clock()
    if now - cometCheckAt < 0.3 then return cometCheckVal end
    cometCheckAt = now
    local ac = Addons.comet
    local ok, v = false, false
    if ac ~= nil and ac.hasComet ~= nil then ok, v = pcall(ac.hasComet) end
    cometCheckVal = (ok and v == true)
    return cometCheckVal
end

-- ใช้ tween เดียวกับ TheForge (hoverCF + CFG.tweenSpeed) ผ่าน __ForgeMS.tweenTo
local function flyTo(targetPos, stopDist, timeout, extraCheck)
    local ms = Addons.ms
    if not (ms and ms.tweenTo) then return false end
    return ms.tweenTo(targetPos, stopDist or 3, timeout or 30, function()
        if Fn.cometActive() then return false end
        if extraCheck and not extraCheck() then return false end
        return alive and CFG.enabled and farmRunning() and playerAlive()
    end)
end

-- ระหว่างสร้างห้อง/รอวาร์ป: ห้าม tween/hover เพื่อไม่ lock CFrame ทับการวาร์ป
local roomLock = false
function Fn.setRoomLock(v)
    roomLock = v
    if not v then return end
    local ms = Addons.ms
    if ms and ms.cancelTween then pcall(ms.cancelTween) end
end

------------------------------------------------------------
-- 6) cooldown notification
------------------------------------------------------------
function Fn.feedRoot()
    local pg = lp:FindFirstChildOfClass("PlayerGui")
    if not pg then return nil end
    local notifications = pg:FindFirstChild("Notifications")
    if notifications then
        local screen = notifications:FindFirstChild("Screen")
        local feed = screen and screen:FindFirstChild("Feed")
        if feed then return feed end
        return notifications
    end
    return pg
end

function Fn.cooldownLabels()
    local root = Fn.feedRoot()
    if not root then return {} end
    local out = {}
    for _, d in ipairs(root:GetDescendants()) do
        if d:IsA("TextLabel") then
            local t = tostring(d.Text or ""):lower()
            if t:find("already fought the boss", 1, true)
                or t:find("already fought", 1, true) then
                table.insert(out, d)
            end
        end
    end
    return out
end

function Fn.labelVisible(l)
    if not l or not l.Parent then return false end
    if l.Visible == false then return false end
    if l.TextTransparency and l.TextTransparency >= 0.99 then return false end
    local p = l.Parent
    local depth = 0
    while p and depth < 8 do
        if p:IsA("GuiObject") and p.Visible == false then return false end
        p = p.Parent
        depth = depth + 1
    end
    return true
end

function Fn.notificationTexts()
    local out = {}
    local root = Fn.feedRoot()
    if not root then return out end
    for _, d in ipairs(root:GetDescendants()) do
        if d:IsA("TextLabel") and Fn.labelVisible(d) then
            local t = tostring(d.Text or "")
            if t ~= "" then out[d] = t end
        end
    end
    return out
end

function Fn.snapshotCooldown()
    local set = {}
    for _, l in ipairs(Fn.cooldownLabels()) do
        if Fn.labelVisible(l) then set[l] = true end
    end
    return set
end

function Fn.hasNewCooldown(baseline)
    for _, l in ipairs(Fn.cooldownLabels()) do
        if Fn.labelVisible(l) and not baseline[l] then
            return true
        end
    end
    return false
end

function Fn.onCooldown(name)
    name = name or CFG.bossName
    -- บอสรีสpawn ตามเวลาจริงเป็นรอบ ๆ (ค่าเริ่มต้นทุก 10 นาที เช่น 00:00, 00:10, 00:20)
    -- โดน cooldown ระหว่าง 00:00-00:10 -> รอถึง 00:11 (รอบถัดไป + 1 นาที)
    local period = math.max(600, CFG.cooldownWaitSec or 600)
    local now = os.time()
    -- ใช้ ceil: ถ้าตอนนี้ตรงขอบพอดี (เช่น 00:10:00) ต้องรอถึง 00:11 ไม่ใช่ข้ามไป 00:21
    local untilT = math.ceil(now / period) * period + 60
    CFG.cooldownUntilBy[name] = untilT
    saveConfig()
    local waitSec = math.max(0, untilT - now)
    local hhmm = os.date("%H:%M", untilT)
    setStatus(T("bossCooldownBossFmt", name, hhmm, math.floor(waitSec)))
end

------------------------------------------------------------
-- Debug: หา key/field cooldown บอสใน Player attributes / Replica / GC tables
------------------------------------------------------------
local bossScan = (function()
    local PATTERNS = { "boss", "cooldown", "cool_down", "cool", "lastfight", "last_fight", "fought", "spawn", "arena", "party", "respawn", "nextfight", "next_fight", "timer", "nextspawn", "next_spawn" }
    local function isRelated(k)
        local low = tostring(k):lower()
        for _, p in ipairs(PATTERNS) do
            if low:find(p, 1, true) then return true end
        end
        return false
    end
    local function fmt(v)
        local tv = type(v)
        if tv == "string" then
            if #v > 160 then return string.format("%q...(%d chars)", v:sub(1, 160), #v) end
            return string.format("%q", v)
        end
        if tv == "number" or tv == "boolean" or tv == "nil" then return tostring(v) end
        if tv == "table" then
            local ok, s = pcall(function() return HttpService:JSONEncode(v) end)
            if ok and s and #s <= 240 then return s end
            return "{table}"
        end
        return tostring(v)
    end

    local function scanTable(label, root, maxDepth)
        local seen, hits, scanned = {}, 0, 0
        local function walk(tbl, path, depth)
            if type(tbl) ~= "table" or seen[tbl] or depth > maxDepth then return end
            seen[tbl] = true
            for k, v in pairs(tbl) do
                if type(k) == "string" or type(k) == "number" then
                    scanned = scanned + 1
                    local p = path .. "." .. tostring(k)
                    if isRelated(k) then
                        hits = hits + 1
                        print(("[AutoBoss][Scan] %s = %s"):format(p, fmt(v)))
                    end
                    if type(v) == "table" and depth < maxDepth then walk(v, p, depth + 1) end
                end
            end
        end
        walk(root, label, 0)
        return hits, scanned
    end

    local function scanAttributes(label, inst)
        if not inst then return end
        local attrs = {}
        local ok = pcall(function()
            for k, v in pairs(inst:GetAttributes()) do attrs[k] = v end
        end)
        local names = {}
        for k in pairs(attrs) do table.insert(names, tostring(k)) end
        table.sort(names)
        print(("[AutoBoss][Scan] %s attributes (%d): %s"):format(label, #names, #names > 0 and table.concat(names, ", ") or "(none)"))
        local hits = scanTable(label .. ".Attributes", attrs, 2)
        if hits == 0 and #names > 0 then
            print(("[AutoBoss][Scan] %s: no boss/cooldown attribute"):format(label))
        end
    end

    local function scanReplicas()
        local rs = game:GetService("ReplicatedStorage")
        for _, name in ipairs({ "ReplicaClient", "ReplicaShared" }) do
            local mod = rs:FindFirstChild(name)
            if mod and mod:IsA("ModuleScript") then
                local ok, api = pcall(require, mod)
                if ok and type(api) == "table" then
                    local keys = {}
                    for k, v in pairs(api) do table.insert(keys, tostring(k) .. ":" .. type(v)) end
                    table.sort(keys)
                    print(("[AutoBoss][Scan] %s API keys: %s"):format(name, table.concat(keys, ", ")))
                    local hits = scanTable(name, api, 3)
                    if hits == 0 then print(("[AutoBoss][Scan] %s: no boss/cooldown field in module table"):format(name)) end
                else
                    print(("[AutoBoss][Scan] require %s failed: %s"):format(name, tostring(api)))
                end
            end
        end
        if type(getgc) ~= "function" then
            print("[AutoBoss][Scan] getgc not available, cannot scan Replica runtime tables")
            return
        end
        local okGC, gc = pcall(getgc)
        if not okGC or type(gc) ~= "table" then
            print("[AutoBoss][Scan] getgc failed")
            return
        end
        local seen, replicaCount, relatedCount, visited = {}, 0, 0, 0
        local function replicaClass(t)
            local cl = t.Class or t._Class or t.class
            if type(cl) == "string" and (t.Data ~= nil or t._Data ~= nil or t.data ~= nil or t.Tags ~= nil or t._Tags ~= nil) then
                return cl
            end
            return nil
        end
        local function walk(tbl, path, depth)
            if type(tbl) ~= "table" or seen[tbl] or depth > 4 or visited > 4000 then return end
            seen[tbl] = true
            visited = visited + 1
            for k, v in pairs(tbl) do
                if type(k) == "string" or type(k) == "number" then
                    local p = path .. "." .. tostring(k)
                    if isRelated(k) then
                        relatedCount = relatedCount + 1
                        print(("[AutoBoss][Scan] %s = %s"):format(p, fmt(v)))
                    end
                    if type(v) == "table" and depth < 4 then walk(v, p, depth + 1) end
                end
            end
        end
        for _, obj in ipairs(gc) do
            if type(obj) == "table" and not seen[obj] then
                local cl = nil
                pcall(function() cl = replicaClass(obj) end)
                if cl then
                    replicaCount = replicaCount + 1
                    local tags = nil
                    pcall(function() tags = obj.Tags or obj._Tags end)
                    print(("[AutoBoss][Scan] Replica-like table Class=%s Tags=%s"):format(tostring(cl), fmt(tags)))
                    walk(obj, "Replica[" .. tostring(cl) .. "]", 0)
                else
                    -- ตาราง GC ทั่วไป: ดูเฉพาะ key ที่เกี่ยวกับบอส/cooldown โดยตรง
                    local keysFound = {}
                    pcall(function()
                        for k, v in pairs(obj) do
                            if (type(k) == "string" or type(k) == "number") and isRelated(k) then
                                table.insert(keysFound, { k = k, v = v })
                            end
                        end
                    end)
                    for _, kv in ipairs(keysFound) do
                        relatedCount = relatedCount + 1
                        print(("[AutoBoss][Scan] GCtable.%s = %s (type=%s)"):format(tostring(kv.k), fmt(kv.v), type(kv.v)))
                    end
                end
            end
        end
        print(("[AutoBoss][Scan] getgc entries=%d replica-like=%d related-keys=%d visited-tables=%d"):format(#gc, replicaCount, relatedCount, visited))
        if relatedCount == 0 then
            print("[AutoBoss][Scan] no boss/cooldown field found in Replica/GC tables")
        end
    end

    local function run()
        print("[AutoBoss][Scan] ===== scan boss cooldown sources =====")
        pcall(scanAttributes, "Player", lp)
        if lp and lp.Character then pcall(scanAttributes, "Character", lp.Character) end
        pcall(scanReplicas)
        print("[AutoBoss][Scan] ===== scan done =====")
    end
    return { run = run }
end)()

-- โหมดทดสอบเล็ก ๆ: เช็คว่าติด cooldown บอสได้ผ่าน PartyService.CreateParty โดยไม่ต้องบินไปประตูไหม
local lastCooldownTestUntil = -1
function Fn.fmtRet(v)
    if type(v) == "table" then
        local ok, s = pcall(function() return HttpService:JSONEncode(v) end)
        if ok and s then return s end
    end
    return tostring(v)
end
function Fn.testCooldownRemote()
    if not CFG.testCooldown then return end
    local cu = Fn.bossCooldownUntil(CFG.bossName)
    if lastCooldownTestUntil == cu then return end
    lastCooldownTestUntil = cu
    local rf = getKnitRF("PartyService", "CreateParty")
    local leaveRf = getKnitRF("PartyService", "Leave")
    pcall(bossScan.run)
    local before = Fn.notificationTexts()
    print("[AutoBoss][TestCooldown] CreateParty from far (not at gate)...")
    local ok, ret = Fn.callRemote(rf, CFG.bossName)
    print(("[AutoBoss][TestCooldown] CreateParty ok=%s return=%s"):format(tostring(ok), Fn.fmtRet(ret)))
    -- รอข้อความแจ้งเตือนใหม่สูงสุด 2 วิ
    local newOnes, t0 = {}, os.clock()
    while os.clock() - t0 < 2 and alive do
        task.wait(0.1)
        for l, t in pairs(Fn.notificationTexts()) do
            if before[l] ~= t and not newOnes[t] then
                newOnes[t] = true
                print(("[AutoBoss][TestCooldown] notification=%q"):format(t))
            end
        end
        if next(newOnes) then break end
    end
    if not next(newOnes) then
        print("[AutoBoss][TestCooldown] no new notification text seen")
    end
    local sawCooldown = false
    for _, l in ipairs(Fn.cooldownLabels()) do
        if Fn.labelVisible(l) then
            sawCooldown = true
            print(("[AutoBoss][TestCooldown] cooldown label=%q"):format(tostring(l.Text)))
        end
    end
    task.wait(0.2)
    -- เรียก Leave เฉพาะเมื่อสร้างปาร์ตี้สำเร็จจริงหรือเจอ cooldown เท่านั้น
    local created = ok and ret ~= nil and ret ~= false
        and not (type(ret) == "table" and (ret.success == false or ret.ok == false or ret.error ~= nil))
    if created or sawCooldown then
        local lok, lret = Fn.callRemote(leaveRf)
        print(("[AutoBoss][TestCooldown] Leave ok=%s return=%s"):format(tostring(lok), Fn.fmtRet(lret)))
    else
        print("[AutoBoss][TestCooldown] CreateParty did not create a party -> skip Leave")
    end
end

------------------------------------------------------------
-- 7) parry integration
------------------------------------------------------------
function Fn.parryApi()
    local ap = Addons.parry
    if ap and ap.setEnabled then return ap end
    return nil
end

-- เปิด parry ให้ชั่วคราวผ่าน setForced (ไม่แตะค่าที่ผู้ใช้ตั้ง ไม่เซฟลงไฟล์)
-- คืน true ถ้าเราเป็นคนบังคับเปิด (ต้องเรียก forceParryRestore ตอนจบ)
local function forceParryOn()
    if not CFG.forceParry then return false end
    local ap = Fn.parryApi()
    if not ap or not ap.setForced then return false end
    local userOn = false
    if ap.getEnabled then
        local ok, v = pcall(ap.getEnabled)
        if ok then userOn = v and true or false end
    end
    if userOn then return false end
    local ok = pcall(ap.setForced, true, "boss")
    return ok and true or false
end

local function forceParryRestore(changed)
    if not changed then return end
    local ap = Fn.parryApi()
    if ap and ap.setForced then pcall(ap.setForced, false, "boss") end
end

------------------------------------------------------------
-- 8) fight
------------------------------------------------------------
function Fn.fightBoss()
    local parryChanged = forceParryOn()
    local t0 = os.clock()

    while alive and CFG.enabled and farmRunning() do
        if Fn.cometActive() then break end
        if not playerAlive() then
            setStatus(T("bossDeadWait"))
            task.wait(0.5)
        elseif os.clock() - t0 > CFG.fightTimeout then
            setStatus(T("bossFightTimeout"))
            break
        else
            local boss = Fn.findBoss()
            if not boss then
                setStatus(T("bossGone"))
                break
            end

            local root = hrp()
            if not root then
                task.wait(0.2)
            else
                local ms = Addons.ms
                local remaining = math.max(0.5, CFG.fightTimeout - (os.clock() - t0))
                local function shouldKeep()
                    return alive and CFG.enabled and farmRunning() and playerAlive()
                end
                local shield = Fn.bossDef().usesShield and Fn.nearestShield(root.Position) or nil
                if shield then
                    -- ขุดเสาโล่ก่อน บอสจะหายอมตะ (ใช้วิธีเดียวกับขุดหิน: ยึดจุดกึ่งกลาง + ด้านที่ตี + offset)
                    setStatus(T("bossMiningShield"))
                    if not isPickaxe(heldTool()) then
                        Fn.equipKind(true)
                    end
                    if ms and ms.combatAttack then
                        ms.combatAttack(function()
                            if shield.Parent and not Fn.looksBroken(shield) then return shield end
                            return nil
                        end, {
                            toolArg = CFG.mineArg,
                            skills = false,
                            isAlive = function() return shield.Parent ~= nil and not Fn.looksBroken(shield) end,
                            shouldContinue = shouldKeep,
                            keepHover = true,
                            timeout = remaining,
                        })
                    else
                        task.wait(0.2)
                    end
                else
                    -- ตีบอส (ใช้วิธีเดียวกับตีมอน: ยึดจุด hitbox + ด้านที่ตี + offset)
                    setStatus(T("bossAttack"))
                    if not heldWeapon() then
                        Fn.equipKind(false)
                    end
                    if not heldWeapon() then
                        setStatus(T("bossNoWeapon"))
                        task.wait(0.5)
                    elseif ms and ms.combatAttack then
                        local cached = nil
                        local function bossCenter()
                            if cached and cached:IsDescendantOf(workspace) then return cached end
                            cached = Fn.bossHitbox(boss)
                            return cached
                        end
                        ms.combatAttack(bossCenter, {
                            isAlive = function()
                                return Fn.isBossModel(boss) and bossCenter() ~= nil
                            end,
                            shouldContinue = shouldKeep,
                            keepHover = true,
                            timeout = remaining,
                        })
                    else
                        task.wait(0.2)
                    end
                end
            end
        end
    end

    forceParryRestore(parryChanged)
    -- ปล่อย hover/tween หลังจบการสู้ ไม่งั้น CFrame ค้างหน้า arena เกมดึงตัวกลับเกาะเริ่มต้นไม่ได้
    local ms = Addons.ms
    if ms and ms.cancelTween then pcall(ms.cancelTween) end
end

------------------------------------------------------------
-- 9) one boss cycle
------------------------------------------------------------
-- รอบบอสตัวไหนล้มติดกันหลายครั้ง (ไม่เจอ gate / บินไปไม่ถึง / ไม่เจอบอสในห้อง ฯลฯ) = พักบอสตัวนั้นชั่วคราว
-- ระหว่างพัก pickBoss() จะข้ามไปบอสตัวถัดไป ถ้าไม่มีตัวไหนพร้อม farm ของ TheForge จะได้ทำงานต่อ
function Fn.noteFail(name)
    name = name or CFG.bossName
    local s = Fn.failState(name)
    s.streak = s.streak + 1
    if s.streak < math.max(1, CFG.failLimit) then return end
    s.pauses = s.pauses + 1
    -- พักนานขึ้นเท่าตัวทุกครั้งที่ล้มซ้ำ (สูงสุด 1800 วิ) กันเสียเวลาบินไปลองใหม่ถี่ๆ
    local sec = math.floor(math.min(1800, CFG.failPauseSec * (2 ^ (s.pauses - 1))))
    s.pausedUntil = os.time() + sec
    s.streak = 0
    setStatus(T("bossFailPauseFmt", sec))
    print(string.format("[AutoBoss] %s failed %d times in a row -> pause %ds, next boss or farm continues", name, CFG.failLimit, sec))
end

-- 2-4) สร้างห้อง + รอวาร์ป (คืน "ok" / "cooldown" / "none"/"off")
function Fn.enterRoom(baseline)
    local tier = CFG[Fn.bossDef().tierKey] or 1
    setStatus(T("bossCreatePartyFmt", CFG.bossName))
    local ok, err = Fn.callRemote(getKnitRF("PartyService", "CreateParty"), CFG.bossName)
    if ok and (Fn.isFailResult(err) or not Fn.partyAccepted(err)) then ok, err = false, "returned false" end
    if not ok and CFG.debug then print("[AutoBoss] CreateParty: " .. tostring(err)) end
    task.wait(0.5)
    if Fn.hasNewCooldown(baseline) then return "cooldown" end
    if not ok then
        setStatus(T("bossCreatePartyFailFmt", tostring(err)))
        task.wait(1)
        return "none"
    end
    if not (alive and CFG.enabled and farmRunning()) then return "off" end

    setStatus(T("bossSetTierFmt", tier))
    local okTier, errTier = Fn.callRemote(getKnitRF("PartyService", "SetTier"), tier)
    if okTier and (Fn.isFailResult(errTier) or not Fn.partyAccepted(errTier)) then okTier, errTier = false, "returned false" end
    task.wait(0.4)
    if Fn.hasNewCooldown(baseline) then return "cooldown" end
    if not okTier then
        setStatus(T("bossSetTierFailFmt", tostring(errTier)))
        task.wait(1)
        return "none"
    end
    if not (alive and CFG.enabled and farmRunning()) then return "off" end

    -- ฟัง BossSpawnService.RE.ArenaLoading / ArenaReady เพื่อรู้ว่าเกมวาร์ปเข้า arena แล้ว
    local arenaSeen = false
    local arenaConns = {}
    local function listenArena(name)
        local ev = Fn.getKnitRE("BossSpawnService", name)
        if not ev then return end
        local ok2, conn = pcall(function()
            return ev.OnClientEvent:Connect(function()
                arenaSeen = true
                setStatus(T("bossArenaLoadingFmt", name))
            end)
        end)
        if ok2 and conn then table.insert(arenaConns, conn) end
    end
    listenArena("ArenaLoading")
    listenArena("ArenaReady")

    setStatus(T("bossActivating"))
    local okAct, errAct = Fn.callRemote(getKnitRF("PartyService", "Activate"))
    if okAct and (Fn.isFailResult(errAct) or not Fn.partyAccepted(errAct)) then okAct, errAct = false, "returned false" end
    if not okAct then
        setStatus(T("bossActivateFailFmt", tostring(errAct)))
        for _, c in ipairs(arenaConns) do pcall(function() c:Disconnect() end) end
        task.wait(1)
        return "none"
    end

    local t0 = os.clock()
    local waitLimit = 7.5 -- รอเกมดึงตัวเข้าห้องบอส 7.5 วิ
    while os.clock() - t0 < waitLimit and alive and CFG.enabled and farmRunning() do
        if Fn.hasNewCooldown(baseline) then break end
        if Fn.findBoss() then break end
        task.wait(0.1)
    end
    for _, c in ipairs(arenaConns) do pcall(function() c:Disconnect() end) end
    if Fn.hasNewCooldown(baseline) then return "cooldown" end
    if not (alive and CFG.enabled and farmRunning()) then return "off" end
    if not Fn.findBoss() then
        setStatus(T("bossNoBossInRoom"))
        task.wait(1)
        return "none"
    end
    return "ok"
end

local function cycle()
    if not (alive and CFG.enabled and farmRunning()) then return end
    if sellRunning then return end
    if Fn.cometActive() then return end
    if Addons.potion and Addons.potion.isBusy and Addons.potion.isBusy() then return end
    if Addons.forge and Addons.forge.isBusy and Addons.forge.isBusy() then return end
    if not playerAlive() then
        setStatus(T("bossWaitRespawn"))
        return
    end

    -- ตรวจ remote ก่อน
    if not getKnitRF("PartyService", "CreateParty")
        or not getKnitRF("PartyService", "SetTier")
        or not getKnitRF("PartyService", "Activate") then
        setStatus(T("bossNoPartyRemote"))
        task.wait(1)
        return "fail"
    end

    local def = Fn.bossDef()
    local _, curNum = Fn.currentIsland()
    if not curNum then
        setStatus(T("bossIslandWait"))
        task.wait(0.5)
        return
    end
    if curNum ~= def.island then
        -- อยู่ผิดเกาะ: ตั้งธงไว้ก่อนย้าย เพื่อให้สคริปต์ตัวใหม่เปิด Auto Boss + farm ต่อเอง
        bossCycleActive = true
        Fn.setRoomLock(true)
        setStatus(T("bossTravelIslandFmt", def.island))
        CFG.resumeBoss, CFG.resumeFarm = true, true
        saveConfig()
        local okTravel, reasonKey = Addons.travelToIsland(def.island, { requireQueue = true })
        if not okTravel then
            CFG.resumeBoss, CFG.resumeFarm = false, false
            saveConfig()
            Fn.setRoomLock(false)
            bossCycleActive = false
            setStatus(T(reasonKey or "bossTravelFailed"))
            return "fail"
        end
        setStatus(T("bossTeleporting"))
        -- รอให้เกมย้ายตัวจริง (สูงสุด 15 วิ) ถ้าไม่ย้ายให้ล้างธงแล้วนับรอบล้ม
        local waitLeft = 15
        local arrived = false
        while waitLeft > 0 and alive and CFG.enabled and farmRunning() do
            local _, nowNum = Fn.currentIsland()
            if nowNum == def.island then arrived = true; break end
            task.wait(0.2)
            waitLeft = waitLeft - 0.2
        end
        Fn.setRoomLock(false)
        bossCycleActive = false
        if not (alive and CFG.enabled and farmRunning()) then return end
        if not arrived then
            CFG.resumeBoss, CFG.resumeFarm = false, false
            saveConfig()
            setStatus(T("bossTravelFailed"))
            return "fail"
        end
        task.wait(0.5)
        if not (alive and CFG.enabled and farmRunning() and playerAlive()) then return end
    end

    local gate = Fn.bossGate()
    if not gate then
        setStatus(T("bossGateMissing"))
        task.wait(1)
        return "fail"
    end
    -- ไปจุดสร้างห้องตามวิธีที่ตั้งไว้: waypoint = วาร์ปไปจุดใกล้บอสก่อนแล้วบินต่อถึงประตู / tween = บินตรงถึงประตูอย่างเดียว
    if CFG.travelMode == "waypoint" then
        local waypointRF = getKnitRF("WaypointService", "RequestTeleport")
        if not waypointRF or not def.waypoint then
            setStatus(T("bossWaypointMissing"))
            task.wait(1)
            return "fail"
        end
        bossCycleActive = true
        Fn.setRoomLock(true)
        setStatus(T("bossWaypointFmt", def.waypoint))
        local beforeRoot = hrp()
        local beforePos = beforeRoot and beforeRoot.Position
        local okWp, replyWp = Fn.callRemote(waypointRF, def.waypoint)
        if not okWp or not Fn.partyAccepted(replyWp) then
            Fn.setRoomLock(false)
            bossCycleActive = false
            setStatus(T("bossWaypointFailFmt", def.waypoint, tostring(replyWp)))
            task.wait(1)
            return "fail"
        end
        -- รอให้เกมวาร์ปตัวจริง (ตำแหน่งเปลี่ยน) สูงสุด 3 วิ ก่อนบินต่อ
        if beforePos then
            local t0 = os.clock()
            while os.clock() - t0 < 3 and alive and CFG.enabled and farmRunning() do
                local r = hrp()
                if r and (r.Position - beforePos).Magnitude > 8 then break end
                task.wait(0.1)
            end
        end
        task.wait(0.3)
        Fn.setRoomLock(false)
        bossCycleActive = false
        if not (alive and CFG.enabled and farmRunning() and playerAlive()) then return end
    end
    -- จุด waypoint ไม่ได้อยู่ตรงประตู ต้องบินต่ออีกช่วงสั้นๆ ไปจุดสร้างห้อง (โหมด tween ใช้เส้นทางนี้เหมือนกัน)
    setStatus(T("bossFly"))
    if not flyTo(gate.Position, 6, 30) then
        -- ถูก comet ตัดกลางคัน: เลิกรอบเงียบๆ แบบเดียวกับบอสอื่น ไม่นับรอบล้ม
        if Fn.cometActive() then return end
        if not (alive and CFG.enabled and farmRunning() and playerAlive()) then return end
        setStatus(T("bossFlyFailed"))
        return "fail"
    end
    if not (alive and CFG.enabled and farmRunning()) then return end
    -- ถึงจุดนี้ถือว่าเริ่มรอบบอสแล้ว: ตั้งก่อน yield เพื่อกัน AutoComet แทรกช่วง 0.25 วิ
    bossCycleActive = true
    task.wait(0.25)
    if not (alive and CFG.enabled and farmRunning() and playerAlive()) then
        Fn.setRoomLock(false)
        bossCycleActive = false
        return
    end
    local baseline = Fn.snapshotCooldown()

    -- ระหว่างสร้างห้อง/รอวาร์ป ห้าม tween/hover (กัน CFrame lock ทับการวาร์ป)
    Fn.setRoomLock(true)
    local ok, res = pcall(Fn.enterRoom, baseline)
    Fn.setRoomLock(false)
    if not ok then bossCycleActive = false; error(res) end
    if res == "cooldown" then
        bossCycleActive = false
        Fn.onCooldown(CFG.bossName)
        return "ok"
    end
    if res ~= "ok" then bossCycleActive = false; return (res == "none") and "fail" or nil end

    -- 5-6) ตีบอส / ขุดเสาโล่
    setStatus(T("bossInRoom"))
    Fn.fightBoss()
    -- รอเกมดึงตัวกลับเกาะเริ่มต้น 7.5 วิ ก่อนคืนการทำงานให้ฟาร์ม/รอบถัดไป
    -- (กัน tween ไป lock CFrame ทับการวาร์ป)
    local waitLeft = 7.5
    while waitLeft > 0 and alive and CFG.enabled and farmRunning() do
        local step = math.min(0.2, waitLeft)
        task.wait(step)
        waitLeft = waitLeft - step
    end
    bossCycleActive = false
    if Fn.hasNewCooldown(baseline) then Fn.onCooldown(CFG.bossName) end
    return "ok"
end

task.spawn(function()
    while alive do
        if not CFG.enabled or not farmRunning() then
            task.wait(0.2)
        elseif sellRunning or sellBusy or (Addons.dungeonBusy and Addons.dungeonBusy()) or (Addons.raidBusy and Addons.raidBusy()) then
            -- กำลังขายของ/อยู่ dungeon: ไม่แย่งเวลา
            task.wait(0.3)
        else
            local target = Fn.pickBoss()
            if not target then
                -- ทุกบอสที่เลือกติด cooldown หรือถูกพักอยู่: ปล่อยให้ farm ของ TheForge ทำงานต่อ
                if CFG.testCooldown then
                    local okTest, errTest = pcall(Fn.testCooldownRemote)
                    if not okTest then print("[AutoBoss][TestCooldown] error: " .. tostring(errTest)) end
                end
                task.wait(1)
            else
                CFG.bossName = target
                local ok, res = pcall(cycle)
                if not ok then
                    bossCycleActive = false
                    roomLock = false
                    forceParryRestore(true) -- error กลางสู้: ปิด parry ที่เราบังคับเปิดไว้
                    if CFG.resumeBoss or CFG.resumeFarm then
                        CFG.resumeBoss, CFG.resumeFarm = false, false
                        saveConfig()
                    end
                    setStatus(T("bossErrorFmt", tostring(res)))
                    if CFG.debug then print("[AutoBoss] error: " .. tostring(res)) end
                    Fn.noteFail(target)
                    task.wait(1.5)
                elseif res == "fail" then
                    Fn.noteFail(target)
                elseif res == "ok" then
                    Fn.resetFail(target)
                    -- จบรอบของบอสตัวนี้แล้ว: ต่อด้วยบอสตัวถัดไปในลิสต์ (ถ้ามี)
                    local nextName = Fn.nextBossName(target)
                    if nextName ~= CFG.bossName then
                        CFG.bossName = nextName
                        saveConfig()
                    end
                end
                task.wait(2)
            end
        end
    end
end)

------------------------------------------------------------
-- 11) hotkey / shutdown
------------------------------------------------------------
local function syncUI()
    local ms = Addons.ms
    if ms and ms.refreshUI then pcall(ms.refreshUI) end
end

local keyConn = UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed or not alive then return end
    if input.KeyCode == Enum.KeyCode.B then
        CFG.enabled = not CFG.enabled
        Fn.resetFail()
        updateStatus()
        syncUI()
    end
end)

Addons.boss = {
    stop = function()
        alive = false
        forceParryRestore(true)
        if keyConn then keyConn:Disconnect() end
        -- ปิดสคริปต์ระหว่างรอย้ายเกาะ: ล้างธงรันต่อ ไม่ให้ค้างไปเปิดเองรอบหน้า
        if CFG.resumeBoss or CFG.resumeFarm then
            CFG.resumeBoss, CFG.resumeFarm = false, false
            saveConfig()
        end
    end,
    setEnabled = function(v)
        CFG.enabled = v and true or false
        Fn.resetFail() -- เปิด/ปิดเอง = เริ่มนับรอบล้มใหม่
        updateStatus()
        syncUI()
    end,
    getEnabled = function()
        return CFG.enabled
    end,
    -- true ระหว่างสร้างห้อง/รอวาร์ป (addon อื่นต้องไม่ tween/hover)
    isWarping = function()
        return roomLock
    end,
    -- true ตั้งแต่เข้าสู้บอสจนจบรอบ (AutoComet ต้องหยุดรอ ไม่แย่ง hover/tween)
    isBusy = function()
        return bossCycleActive
    end,
    -- true เมื่อเปิด AutoBoss และมีบอสในลิสต์อย่างน้อย 1 ตัวที่พร้อมทำ (ไม่ติด cooldown/ไม่ถูกพัก)
    shouldRun = function()
        return CFG.enabled and farmRunning() and Fn.pickBoss() ~= nil
    end,
    getBossName = function()
        return CFG.bossName
    end,
    getBossList = function()
        local out = {}
        for i, n in ipairs(CFG.bossList) do out[i] = n end
        return out
    end,
    setBossList = function(names)
        local list = Fn.normalizeBossList(names)
        if #list == 0 then return false end
        if CFG.enabled or bossCycleActive or roomLock then
            setStatus(T("bossTargetBusy"))
            syncUI()
            return false
        end
        local same = (#list == #CFG.bossList)
        if same then
            for i = 1, #list do
                if list[i] ~= CFG.bossList[i] then same = false; break end
            end
        end
        if same then return true end
        CFG.bossList = list
        local inList = false
        for _, n in ipairs(list) do
            if n == CFG.bossName then inList = true end
        end
        if not inList then CFG.bossName = list[1] end
        Fn.resetFail()
        saveConfig()
        syncUI()
        return true
    end,
    getTier = function()
        return CFG[Fn.bossDef().tierKey] or 1
    end,
    setTier = function(v)
        local key = Fn.bossDef().tierKey
        local n = math.floor(tonumber(v) or CFG[key] or 1)
        CFG[key] = math.clamp(n, 1, 4)
        saveConfig()
        syncUI()
    end,
    -- ค่า Tier แยกตามชื่อบอส (ใช้กับช่อง Tier ทั้ง 3 ช่องใน UI)
    getTierFor = function(name)
        local def = BOSSES[name] or Fn.bossDef()
        return CFG[def.tierKey] or 1
    end,
    setTierFor = function(name, v)
        local def = BOSSES[name]
        if not def then return end
        local n = math.floor(tonumber(v) or CFG[def.tierKey] or 1)
        CFG[def.tierKey] = math.clamp(n, 1, 4)
        saveConfig()
        syncUI()
    end,
    getCooldownWait = function()
        return CFG.cooldownWaitSec
    end,
    setCooldownWait = function(v)
        CFG.cooldownWaitSec = math.clamp(tonumber(v) or CFG.cooldownWaitSec, 600, 3600)
        saveConfig()
        syncUI()
    end,
    getTravelMode = function()
        return CFG.travelMode
    end,
    setTravelMode = function(mode)
        if mode ~= "waypoint" and mode ~= "tween" then return false end
        if CFG.travelMode == mode then return true end
        CFG.travelMode = mode
        saveConfig()
        syncUI()
        return true
    end,
    getStatus = function()
        return statusText
    end,
    -- เรียกเองได้จาก console: Addons.boss.scanBossCooldown()
    scanBossCooldown = function()
        pcall(bossScan.run)
    end,
}
task.defer(syncUI)
-- รันต่อหลังย้ายเกาะ: เปิด farm + Auto Boss ตามธงที่เซฟไว้ก่อนเทเลพอร์ต
task.defer(function()
    if not alive then return end
    if resumeBoss then
        CFG.enabled = true
        Fn.resetFail()
        updateStatus()
    end
    if resumeFarm then
        local ms = Addons.ms
        if ms and ms.startFarm and not farmRunning() then pcall(ms.startFarm) end
    end
    if resumeBoss then syncUI() end
end)
task.defer(function()
    task.wait(2)
    if alive then pcall(bossScan.run) end
end)

end)()

-- ============================================================
Boot.advance(84)
-- 3) AUTO COMET
-- ============================================================

;(function()
--[[
  The Forge | Auto Comet (addon)
  ใช้ร่วมกับ TheForge.lua, AutoParry.lua, AutoBoss.lua
  Use together with TheForge.lua, AutoParry.lua, AutoBoss.lua

  วิธีใช้ / how to use:
    1) รัน TheForge.lua ก่อน
    2) รัน AutoParry.lua / AutoBoss.lua (ถ้าใช้)
    3) รันสคริปต์นี้ "หลัง" สุดท้าย
    4) การ์ด Auto comet / Comet hit delay จะโผล่ในเมนู TheForge
       ถ้าไม่เจอเมนู จะสร้างกล่องเล็กๆ ให้แทน

  ทำอะไร:
    - เฝ้า workspace.CometRocks ถ้ามี CometRock (เช่น CometRock, CometRock2)
    - บินไปที่ Comet Rock แล้วถือพิกแอกซ์ตีจนแตก/หายไป
    - ทำก่อนงานอื่น: AutoBoss จะหยุดรอระหว่างมี Comet Rock
    - เปิด/ปิดด้วยการ์ด หรือปุ่ม C

  หมายเหตุ:
    - Comet Rock ตกจากฟ้า สคริปต์จะตามตำแหน่งล่าสุดทุกเฟรม
    - ถ้าตีแล้วไม่แตกภายใน 25 วิ จะข้ามก้อนนั้นกันค้าง
    - ถ้า TheForge กำลัง farm rock/monster อยู่แล้วแย่งกันเคลื่อนตัว
      ให้ปิด farm ชั่วคราวระหว่างตี comet หรือรวมสคริปต์เข้าด้วยกัน
]]

if not game:IsLoaded() then game.Loaded:Wait() end

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")
local lp = Players.LocalPlayer

------------------------------------------------------------
-- 1) CONFIG
------------------------------------------------------------
local CFG = {
    enabled = false,     -- เริ่มปิดก่อน
    flySpeed = 90,       -- ความเร็วบินไป comet (studs/วิ)
    standoff = 5,        -- ระยะยืนตี (studs)
    hitDelayMs = 250,    -- ระยะห่างระหว่างการตี (ms)
    cometTimeout = 25,   -- ตีไม่แตกภายในกี่วิ แล้วข้าม
    debug = false,       -- พิมพ์ log ใน console
}

-- config รวมไฟล์เดียวกับตัวหลัก (ForgeMineSell_config.json หัวข้อ addons.comet)
Addons.cfg.comet = CFG

local function saveConfig()
    if Addons.save then Addons.save() end
end

local function loadConfig()
    local data = Addons.readSection("comet", "AutoComet_config.json")
    if not data then return end
    for k, v in pairs(data) do
        if CFG[k] ~= nil and type(v) == type(CFG[k]) then
            CFG[k] = v
        end
    end
end

loadConfig()
CFG.flySpeed = math.clamp(tonumber(CFG.flySpeed) or 90, 20, 300)
CFG.standoff = math.clamp(tonumber(CFG.standoff) or 5, 1, 30)
CFG.hitDelayMs = math.clamp(math.floor(tonumber(CFG.hitDelayMs) or 250), 80, 2000)
CFG.cometTimeout = math.clamp(tonumber(CFG.cometTimeout) or 25, 5, 120)

------------------------------------------------------------
-- 2) state / helpers
------------------------------------------------------------
local alive = true
local active = false
-- ทำงานเฉพาะเมื่อกด Start Farm ใน TheForge แล้วเท่านั้น
local function farmRunning()
    local ms = Addons.ms
    return ms ~= nil and ms.isRunning ~= nil and ms.isRunning() == true
end
local statusText = "รอ Comet Rock"
local updateStatus = function() end

local function setStatus(s)
    statusText = s
    if CFG.debug then print("[AutoComet] " .. tostring(s)) end
    local ms = Addons.ms
    if ms and ms.setStatus then pcall(ms.setStatus, s) end
    updateStatus()
end

local function char()
    return lp.Character
end

local function hrp(): any
    local c = char()
    return c and c:FindFirstChild("HumanoidRootPart")
end

local function humanoid()
    local c = char()
    return c and c:FindFirstChildOfClass("Humanoid")
end

local function playerAlive()
    local hum = humanoid()
    return hum ~= nil and hum.Health > 0
end

local function heldTool()
    local c = char()
    return c and c:FindFirstChildOfClass("Tool")
end

local function isPickaxe(t)
    return t ~= nil and (t.Name == "Pickaxe" or t.Name:lower():find("pickaxe", 1, true) ~= nil)
end


function Fn.findPickaxe()
    for _, t in ipairs(Fn.allTools()) do
        if isPickaxe(t) then return t end
    end
    return nil
end


function Fn.equipPickaxe()
    if isPickaxe(heldTool()) then return true end
    return Fn.equipTool(Fn.findPickaxe())
end

------------------------------------------------------------
-- 3) tool activation
------------------------------------------------------------
local function getToolRemote()
    return Addons.findKnitRemote("ToolService", "ToolActivated")
end

local toolRemote = nil
local toolRemoteAt = 0

function Fn.activatePickaxe()
    local now = os.clock()
    if not toolRemote or now - toolRemoteAt > 2 then
        toolRemote = getToolRemote()
        toolRemoteAt = now
    end
    if toolRemote then
        invokeWithTimeout(toolRemote, 8, "Pickaxe")
    end
    local tool = heldTool()
    if tool then
        pcall(function() tool:Activate() end)
    end
end

------------------------------------------------------------
-- 4) comet helpers
------------------------------------------------------------
local ignored = setmetatable({}, { __mode = "k" })
local firstSeen = setmetatable({}, { __mode = "k" })

local function partOf(obj)
    if not obj then return nil end
    if obj:IsA("BasePart") then return obj end
    if obj:IsA("Model") and obj.PrimaryPart then return obj.PrimaryPart end
    return obj:FindFirstChildWhichIsA("BasePart", true)
end

function Fn.isCometName(name)
    return name == "CometRock" or name:match("^CometRock%d+$") ~= nil
end

function Fn.looksGone(obj)
    if not obj or not obj.Parent then return true end
    local mainPart = obj:IsA("BasePart") and obj or partOf(obj)
    if not mainPart or not mainPart.Parent then return true end
    if mainPart.Transparency >= 0.9 then return true end
    -- อ่านทีละช่องและรับเฉพาะค่าตัวเลข: ถ้า attribute "Health" เป็นข้อความ จะไม่บังค่า "HP" ที่เป็นตัวเลข
    local h = mainPart:GetAttribute("Health")
    if type(h) ~= "number" then h = mainPart:GetAttribute("HP") end
    if type(h) ~= "number" then h = obj:GetAttribute("Health") end
    if type(h) ~= "number" then h = obj:GetAttribute("HP") end
    if type(h) == "number" and h <= 0 then return true end
    for _, d in ipairs(obj:GetDescendants()) do
        if d:IsA("Humanoid") and d.Health <= 0 then return true end
        if d:IsA("BoolValue") and (d.Name == "Broken" or d.Name == "Dead") and d.Value then
            return true
        end
        if (d:IsA("NumberValue") or d:IsA("IntValue"))
            and (d.Name == "Health" or d.Name == "HP") and d.Value <= 0 then
            return true
        end
    end
    return false
end

function Fn.findComets()
    local folder = workspace:FindFirstChild("CometRocks")
    if not folder then return {} end

    local list = {}
    local seen = {}

    local function add(obj)
        if seen[obj] or ignored[obj] then return end
        -- ถ้าเป็นลูกของ comet ที่เพิ่มไปแล้ว ไม่ต้องนับซ้ำ
        local anc = obj.Parent
        while anc and anc ~= folder do
            if seen[anc] then return end
            anc = anc.Parent
        end
        if Fn.looksGone(obj) then return end
        local part = partOf(obj)
        if not part or not part.Parent or Fn.looksGone(part) then return end
        seen[obj] = true
        table.insert(list, { model = obj, part = part })
    end

    for _, c in ipairs(folder:GetChildren()) do
        if Fn.isCometName(c.Name) then
            add(c)
        end
    end
    -- สแกนลูกซ้อนเสมอ (ไม่ใช่เฉพาะตอนไม่มี comet ชั้นบน) กัน comet ซ้อนถูกข้าม
    for _, d in ipairs(folder:GetDescendants()) do
        if (d:IsA("BasePart") or d:IsA("Model")) and Fn.isCometName(d.Name) then
            add(d)
        end
    end
    return list
end

function Fn.hasComet()
    return alive and CFG.enabled and farmRunning() and #Fn.findComets() > 0
end

local bossBusy -- forward decl: checkTimeout อยู่ก่อนตัวจริง (ถ้าไม่ประกาศ จะกลายเป็น global nil)
local function checkTimeout(entry)
    local now = os.clock()
    -- ระหว่างที่ AutoBoss/Dungeon/Raid ยึดเวลา ไม่นับเวลา pause เข้า timeout ของ comet
    if bossBusy() or (Addons.dungeonBusy and Addons.dungeonBusy()) or (Addons.raidBusy and Addons.raidBusy()) then
        firstSeen[entry.model] = now
        return false
    end
    local t = firstSeen[entry.model]
    if not t then
        firstSeen[entry.model] = now
        return false
    end
    if now - t > CFG.cometTimeout then
        ignored[entry.model] = true
        return true
    end
    return false
end

------------------------------------------------------------
-- 5) chase / mine comet
------------------------------------------------------------
function Fn.facePosition(pos)
    local ms = Addons.ms
    if ms and ms.faceTo then
        ms.faceTo(pos, true) -- AutoComet เป็นเจ้าของการหัน (สิทธิ์สูงกว่า AutoParry)
        return
    end
    local root = hrp()
    if not root then return end
    local p = root.Position
    local flat = Vector3.new(pos.X, p.Y, pos.Z)
    if (flat - p).Magnitude > 0.1 then
        root.CFrame = CFrame.lookAt(p, flat)
    end
end

bossBusy = function()
    if sellRunning then return true end
    local ap = Addons.potion
    if ap and ap.isBusy and ap.isBusy() then return true end
    local af = Addons.forge
    if af and af.isBusy and af.isBusy() then return true end
    local ab = Addons.boss
    if not ab then return false end
    if ab.isBusy and ab.isBusy() then return true end
    return ab.isWarping ~= nil and ab.isWarping() == true
end

-- ใช้ tween เดียวกับ TheForge (hoverCF + CFG.tweenSpeed) ผ่าน __ForgeMS.tweenTo
-- บินตามตำแหน่งล่าสุดของ comet (comet ตกจากฟ้า ตำแหน่งเปลี่ยนได้)
function Fn.flyToComet(entry)
    local ms = Addons.ms
    if not (ms and ms.tweenTo) then return false end
    return ms.tweenTo(function()
        local part = entry.part
        if not part or not part.Parent or Fn.looksGone(entry.model) or Fn.looksGone(part) then return nil end
        return part.Position
    end, CFG.standoff + 1.5, 15, function()
        local part = entry.part
        return alive and CFG.enabled and farmRunning() and playerAlive() and not bossBusy()
            and not sellRunning and not sellBusy and not (Addons.dungeonBusy and Addons.dungeonBusy()) and not (Addons.raidBusy and Addons.raidBusy())
            and part ~= nil and part.Parent ~= nil
            and not Fn.looksGone(entry.model) and not Fn.looksGone(part)
    end)
end

function Fn.huntComet()
    while alive and CFG.enabled and farmRunning() and not sellRunning and not sellBusy
        and not (Addons.dungeonBusy and Addons.dungeonBusy()) and not (Addons.raidBusy and Addons.raidBusy()) do
        -- AutoBoss กำลังสู้บอส/สร้างห้อง/วาร์ป: หยุดพักก่อน อย่าไป tween หรือตีทับ
        if bossBusy() then
            active = false
            return
        end
        local comets = Fn.findComets()
        if #comets == 0 then
            active = false
            setStatus("รอ Comet Rock")
            return
        end

        local root = hrp()
        if not root then
            task.wait(0.2)
        else
            local target, bestD = nil, math.huge
            for _, c in ipairs(comets) do
                -- comet อาจหายไปแล้ว: เช็คก่อนอ่านตำแหน่ง กัน error
                if c.part and c.part.Parent then
                    local d = (c.part.Position - root.Position).Magnitude
                    if d < bestD then
                        target = c
                        bestD = d
                    end
                end
            end

            if not target then
                task.wait(0.2)
            elseif checkTimeout(target) then
                setStatus("ข้าม Comet Rock ที่ค้าง")
            else
                active = true
                setStatus("เจอ Comet Rock — บินไปตีก่อน")
                if not playerAlive() then
                    task.wait(0.3)
                else
                    local tp = target.part and target.part.Parent and target.part.Position
                    local dist = tp and (root.Position - tp).Magnitude or 0
                    if tp and dist > CFG.standoff + 3 then
                        Fn.flyToComet(target)
                        -- ระหว่างบิน AutoBoss อาจเริ่มทำงาน (หรือมี addon อื่นแทรก) -> หยุดทันที
                        if bossBusy() or (Addons.dungeonBusy and Addons.dungeonBusy()) or (Addons.raidBusy and Addons.raidBusy()) then
                            active = false
                            return
                        end
                    end

                    if not (alive and CFG.enabled and farmRunning()) then break end
                    if tp and target.part.Parent and not Fn.looksGone(target.model) and not Fn.looksGone(target.part) then
                        if Fn.equipPickaxe() then
                            local r2 = hrp()
                            if r2 then Fn.facePosition(target.part.Position) end
                            Fn.activatePickaxe()
                        else
                            setStatus("ไม่มีพิกแอกซ์ในกระเป๋า")
                            task.wait(0.5)
                        end
                    end
                    task.wait(CFG.hitDelayMs / 1000)
                end
            end
        end
    end
end

task.spawn(function()
    while alive do
        if not CFG.enabled or not farmRunning() then
            active = false
            task.wait(0.2)
        elseif sellRunning or sellBusy or (Addons.dungeonBusy and Addons.dungeonBusy()) or (Addons.raidBusy and Addons.raidBusy()) then
            active = false
            task.wait(0.2)
        elseif bossBusy() then
            active = false
            task.wait(0.2)
        else
            local ok, err = pcall(function()
                if #Fn.findComets() > 0 then
                    Fn.huntComet()
                else
                    active = false
                    if statusText ~= "รอ Comet Rock" then
                        setStatus("รอ Comet Rock")
                    end
                    task.wait(0.1)
                end
            end)
            if not ok then
                setStatus("error: " .. tostring(err))
                if CFG.debug then print("[AutoComet] error: " .. tostring(err)) end
                task.wait(1)
            end
        end
    end
end)

------------------------------------------------------------
-- 7) hotkey / shutdown
------------------------------------------------------------
local function syncUI()
    local ms = Addons.ms
    if ms and ms.refreshUI then pcall(ms.refreshUI) end
end

local keyConn = UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed or not alive then return end
    if input.KeyCode == Enum.KeyCode.C then
        CFG.enabled = not CFG.enabled
        if not CFG.enabled then setStatus("ปิด / off") end
        saveConfig()
        updateStatus()
        syncUI()
    end
end)

Addons.comet = {
    stop = function()
        alive = false
        if keyConn then keyConn:Disconnect() end
    end,
    hasComet = function()
        return Fn.hasComet()
    end,
    isActive = function()
        return active
    end,
    getEnabled = function()
        return CFG.enabled
    end,
    setEnabled = function(v)
        CFG.enabled = v and true or false
        if not CFG.enabled then setStatus("ปิด / off") end
        saveConfig()
        updateStatus()
        syncUI()
    end,
    getHitDelay = function()
        return CFG.hitDelayMs
    end,
    setHitDelay = function(v)
        CFG.hitDelayMs = math.clamp(tonumber(v) or CFG.hitDelayMs, 80, 2000)
        saveConfig()
        syncUI()
    end,
    getStatus = function()
        return statusText
    end,
}
task.defer(syncUI)

end)()

-- ============================================================
Boot.advance(86)
-- 3b) AUTO SANTA GIFTS
-- ============================================================

;(function()
--[[
  The Forge | Auto Santa Gifts (addon)
  ใช้ร่วมกับ TheForge.lua (addon ในตัว ต้องรันหลัง section 3)

  ทำอะไร:
    - เฝ้า workspace.Debris.SantaGifts ถ้ามี Gift (Model/Part: Gift2, Gift3, ...) ให้บินไปชน Box เพื่อเก็บก่อนงานอื่น
    - Gift เก็บด้วยการสัมผัส (touch) จึงไม่ต้องมี remote: บินเข้าไปที่ Box แล้ว hover ค้างจนของหาย
    - ทำตอนกด Start Farm เหมือน Auto Comet; หยุดรอ Comet/Boss/Potion/Forge/ขาย/Dungeon/Raid
    - ชนแล้วไม่หายภายใน CFG.timeoutSec จะข้ามชิ้นนั้น กันค้าง
]]

local lp = game:GetService("Players").LocalPlayer

------------------------------------------------------------
-- 1) CONFIG
------------------------------------------------------------
local CFG = {
    enabled = false,     -- เริ่มปิดก่อน
    timeoutSec = 15,     -- ชนแล้ว Gift ไม่หายภายในกี่วิ แล้วข้ามชิ้นนั้น (5-120)
    touchDelayMs = 150,  -- ระยะห่างระหว่างรอบที่ยืนชน (ms)
    debug = false,       -- พิมพ์ log ใน console
}

-- config รวมไฟล์เดียวกับตัวหลัก (ForgeMineSell_config.json หัวข้อ addons.santa)
Addons.cfg.santa = CFG

local function saveConfig()
    if Addons.save then Addons.save() end
end

local function loadConfig()
    local data = Addons.readSection("santa")
    if not data then return end
    for k, v in pairs(data) do
        if CFG[k] ~= nil and type(v) == type(CFG[k]) then
            CFG[k] = v
        end
    end
end

loadConfig()
CFG.timeoutSec = math.clamp(tonumber(CFG.timeoutSec) or 15, 5, 120)
CFG.touchDelayMs = math.clamp(math.floor(tonumber(CFG.touchDelayMs) or 150), 50, 2000)

------------------------------------------------------------
-- 2) state / helpers
------------------------------------------------------------
local alive = true
local active = false
local statusText = ""
local updateStatus = function() end

local function farmRunning()
    local ms = Addons.ms
    return ms ~= nil and ms.isRunning ~= nil and ms.isRunning() == true
end

-- ข้อความผ่านระบบภาษา (key อยู่ใน TEXT TH/EN) ถ้าหาไม่เจอใช้ fallback
local function T(key, fallback)
    local ms = Addons.ms
    if ms and ms.getText then
        local ok, v = pcall(ms.getText, key)
        if ok and type(v) == "string" and v ~= "" then return v end
    end
    return fallback
end

local function setStatus(s)
    statusText = s
    if CFG.debug then print("[AutoSanta] " .. tostring(s)) end
    local ms = Addons.ms
    if ms and ms.setStatus then pcall(ms.setStatus, s) end
    updateStatus()
end

local function char()
    return lp.Character
end

local function hrp()
    local c = char()
    return c and c:FindFirstChild("HumanoidRootPart")
end

local function humanoid()
    local c = char()
    return c and c:FindFirstChildOfClass("Humanoid")
end

local function playerAlive()
    local hum = humanoid()
    return hum ~= nil and hum.Health > 0
end

------------------------------------------------------------
-- 3) gift helpers
------------------------------------------------------------
local ignored = setmetatable({}, { __mode = "k" })
local firstSeen = setmetatable({}, { __mode = "k" })

function Fn.giftFolder()
    local debris = workspace:FindFirstChild("Debris")
    return debris and debris:FindFirstChild("SantaGifts")
end

-- Part ที่ต้องบินไปชน: ใช้ลูกชื่อBox ก่อน ถ้าไม่มีค่อย fallback part หลักของ Model
function Fn.boxPart(gift)
    if not gift or not gift.Parent then return nil end
    if gift:IsA("BasePart") then return gift end
    local box = gift:FindFirstChild("Box")
    if box and box:IsA("BasePart") then return box end
    if gift.PrimaryPart then return gift.PrimaryPart end
    return gift:FindFirstChildWhichIsA("BasePart", true)
end

-- ทุกชิ้นที่อยู่ใน SantaGifts ยกเว้น GiftCollected (ของที่เปิด/เก็บแล้ว) และที่ข้ามไปแล้ว
-- ไม่กรอง Transparency ของ Box เพราะ Box อาจเป็น hitbox โปร่งใสได้
function Fn.findGifts()
    local folder = Fn.giftFolder()
    if not folder then return {} end
    local list = {}
    for _, c in ipairs(folder:GetChildren()) do
        if (c:IsA("Model") or c:IsA("BasePart")) and c.Parent == folder and not ignored[c]
            and not c.Name:find("Collected", 1, true) then
            local part = Fn.boxPart(c)
            if part and part.Parent then
                list[#list + 1] = { model = c, part = part }
            end
        end
    end
    return list
end

function Fn.hasGift()
    return alive and CFG.enabled and farmRunning() and #Fn.findGifts() > 0
end

function Fn.callBool(fn)
    if type(fn) ~= "function" then return false end
    local ok, v = pcall(fn)
    return ok and v == true
end

function Fn.dungeonBusyNow()
    return Addons.dungeon ~= nil and Fn.callBool(Addons.dungeon.isBusy)
end

function Fn.raidBusyNow()
    return Addons.raid ~= nil and Fn.callBool(Addons.raid.isBusy)
end

-- addon ที่ได้คิวก่อน santa: ระหว่างนั้นห้ามขยับ/แย่ง tween
function Fn.higherBusy()
    if sellRunning or sellBusy then return true end
    local ap = Addons.potion
    if ap and ap.isBusy and ap.isBusy() then return true end
    local af = Addons.forge
    if af and af.isBusy and af.isBusy() then return true end
    local ab = Addons.boss
    if ab then
        if ab.isBusy and ab.isBusy() then return true end
        if ab.isWarping and ab.isWarping() then return true end
    end
    local ac = Addons.comet
    if ac and ac.hasComet then
        local ok, v = pcall(ac.hasComet)
        if ok and v then return true end
    end
    if Fn.dungeonBusyNow() or Fn.raidBusyNow() then return true end
    return false
end

local function checkTimeout(entry)
    local now = os.clock()
    -- ระหว่างรอ addon อื่น ไม่นับเวลาเข้า timeout ของ gift
    if Fn.higherBusy() then
        firstSeen[entry.model] = now
        return false
    end
    local t = firstSeen[entry.model]
    if not t then
        firstSeen[entry.model] = now
        return false
    end
    if now - t > CFG.timeoutSec then
        ignored[entry.model] = true
        return true
    end
    return false
end

------------------------------------------------------------
-- 4) fly / collect
------------------------------------------------------------
-- บินไปที่ Box ของ gift (ติดตามตำแหน่งล่าสุด) แล้ว hover ค้างเพื่อให้ Touched ทำงาน
function Fn.flyToGift(entry)
    local ms = Addons.ms
    if not (ms and ms.tweenTo) then return false end
    return ms.tweenTo(function()
        local part = entry.part
        if not part or not part.Parent or entry.model.Parent ~= Fn.giftFolder() then return nil end
        return part.Position
    end, 1, 10, function()
        local part = entry.part
        return alive and CFG.enabled and farmRunning() and playerAlive() and not Fn.higherBusy()
            and not sellRunning and not sellBusy and not Fn.dungeonBusyNow() and not Fn.raidBusyNow()
            and part ~= nil and part.Parent ~= nil
            and entry.model.Parent == Fn.giftFolder()
    end)
end

function Fn.huntGifts()
    while alive and CFG.enabled and farmRunning() and not sellRunning and not sellBusy
        and not Fn.dungeonBusyNow() and not Fn.raidBusyNow() do
        if Fn.higherBusy() then
            active = false
            return
        end
        local gifts = Fn.findGifts()
        if #gifts == 0 then
            active = false
            setStatus(T("santaStatusWait", "รอ Santa Gift"))
            return
        end

        local root = hrp()
        if not root then
            task.wait(0.2)
        else
            local target, bestD = nil, math.huge
            for _, g in ipairs(gifts) do
                -- gift อาจหายไปแล้ว: เช็คก่อนอ่านตำแหน่ง กัน error
                if g.part and g.part.Parent then
                    local d = (g.part.Position - root.Position).Magnitude
                    if d < bestD then
                        target = g
                        bestD = d
                    end
                end
            end

            if not target then
                task.wait(0.2)
            elseif checkTimeout(target) then
                setStatus(T("santaStatusSkip", "ข้าม Santa Gift ที่ค้าง"))
            else
                active = true
                setStatus(T("santaStatusFound", "เจอ Santa Gift — บินไปเก็บก่อน"))
                if not playerAlive() then
                    task.wait(0.3)
                else
                    local gp = target.part and target.part.Parent and target.part.Position
                    if gp and (root.Position - gp).Magnitude > 1.5 then
                        Fn.flyToGift(target)
                        if Fn.higherBusy() then
                            active = false
                            return
                        end
                    end
                    if not (alive and CFG.enabled and farmRunning()) then break end
                    -- ยืนชนค้างที่ Box: Gift จะหายเมื่อ Touched ทำงาน (ไม่ยิง remote เอง)
                    task.wait(CFG.touchDelayMs / 1000)
                end
            end
        end
    end
end

task.spawn(function()
    while alive do
        if not CFG.enabled or not farmRunning() then
            active = false
            task.wait(0.2)
        elseif sellRunning or sellBusy or Fn.dungeonBusyNow() or Fn.raidBusyNow() then
            active = false
            task.wait(0.2)
        elseif Fn.higherBusy() then
            active = false
            task.wait(0.2)
        else
            local ok, err = pcall(function()
                if #Fn.findGifts() > 0 then
                    Fn.huntGifts()
                else
                    active = false
                    local waitText = T("santaStatusWait", "รอ Santa Gift")
                    if statusText ~= waitText then setStatus(waitText) end
                    task.wait(0.1)
                end
            end)
            if not ok then
                setStatus("error: " .. tostring(err))
                if CFG.debug then print("[AutoSanta] error: " .. tostring(err)) end
                task.wait(1)
            end
        end
    end
end)

------------------------------------------------------------
-- 5) shutdown / API
------------------------------------------------------------
local function syncUI()
    local ms = Addons.ms
    if ms and ms.refreshUI then pcall(ms.refreshUI) end
end

-- พิมพ์สาเหตุลง console ครั้งเดียวตอนเปิดสวิตช์ ไว้ไล่สาเหตุว่าทำไมไม่บิน
function Fn.reportState()
    local ms = Addons.ms
    local ac = Addons.comet
    local cometOn = false
    if ac ~= nil and ac.hasComet ~= nil then
        local okC, vC = pcall(ac.hasComet)
        cometOn = okC and vC == true
    end
    print(("[AutoSanta] enabled=%s farm=%s folder=%s gifts=%d sell=%s/%s dungeon=%s raid=%s comet=%s")
        :format(tostring(CFG.enabled), tostring(farmRunning()), tostring(Fn.giftFolder() ~= nil), #Fn.findGifts(),
            tostring(sellRunning), tostring(sellBusy), tostring(Fn.dungeonBusyNow()), tostring(Fn.raidBusyNow()),
            tostring(cometOn)))
end

Addons.santa = {
    stop = function()
        alive = false
        active = false
    end,
    hasGift = function()
        return Fn.hasGift()
    end,
    isActive = function()
        return active
    end,
    getEnabled = function()
        return CFG.enabled
    end,
    setEnabled = function(v)
        CFG.enabled = v and true or false
        if not CFG.enabled then
            active = false
            setStatus(T("santaStatusOff", "ปิด / off"))
        else
            task.defer(function()
                task.wait(0.3)
                if alive then pcall(Fn.reportState) end
            end)
        end
        saveConfig()
        syncUI()
    end,
    getTimeout = function()
        return CFG.timeoutSec
    end,
    setTimeout = function(v)
        CFG.timeoutSec = math.clamp(tonumber(v) or CFG.timeoutSec, 5, 120)
        saveConfig()
        syncUI()
    end,
    getStatus = function()
        return statusText
    end,
}
task.defer(syncUI)

end)()

-- ============================================================
Boot.advance(88)
-- 4) AUTO POTION
-- ============================================================

;(function()
local Players = game:GetService("Players")
local lp = Players.LocalPlayer

local CFG = {
    enabled = false,     -- เริ่มปิดก่อน
    intervalMin = 3,     -- กิน potion ทุกกี่นาที (1-5)
    buyCount = 3,        -- ซื้อ potion เพิ่มกี่ชิ้นเมื่อหมด (1-10)
    debug = false,
}

Addons.cfg.potion = CFG

local function saveConfig()
    if Addons.save then Addons.save() end
end

local function loadConfig()
    local data = Addons.readSection("potion", "AutoPotion_config.json")
    if not data then return end
    for k, v in pairs(data) do
        if CFG[k] ~= nil and type(v) == type(CFG[k]) then
            CFG[k] = v
        end
    end
end

loadConfig()
CFG.intervalMin = math.clamp(math.floor(tonumber(CFG.intervalMin) or 3), 1, 5)
CFG.buyCount = math.clamp(math.floor(tonumber(CFG.buyCount) or 3), 1, 10)

local alive = true
local tripActive = false
local statusText = "Potion: พร้อม"
local POTIONS = {
    { id = "LuckPotion2", label = "Luck Potion II" },
    { id = "MinerPotion2", label = "Miner Potion II" },
    { id = "MinerPotion1", label = "Miner Potion I", ids = { "MinerPotion1", "Miner Potion I", "MinerPotion" } },
    { id = "Fungi's Potion", label = "Fungi's Potion", ids = { "Fungi's Potion", "FungiPotion", "FungisPotion" } },
}

function Fn.potionIds(p)
    if type(p.ids) == "table" then return p.ids end
    return { p.id }
end

function Fn.normName(s)
    return tostring(s or ""):lower():gsub("[^%w]", "")
end

local function farmRunning()
    local ms = Addons.ms
    return ms ~= nil and ms.isRunning ~= nil and ms.isRunning() == true
end

local function setStatus(s)
    statusText = s
    if CFG.debug then print("[AutoPotion] " .. tostring(s)) end
    local ms = Addons.ms
    if ms and ms.setStatus then pcall(ms.setStatus, s) end
end

local function syncUI()
    local ms = Addons.ms
    if ms and ms.refreshUI then pcall(ms.refreshUI) end
end

local function hrp(): any
    local c = lp.Character
    return c and c:FindFirstChild("HumanoidRootPart")
end

local function playerAlive()
    local c = lp.Character
    local hum = c and c:FindFirstChildOfClass("Humanoid")
    return hum ~= nil and hum.Health > 0
end

local function getToolRemote()
    return Fn.getRemote("ToolService", "ToolActivated")
end

local toolRemote = nil
local toolRemoteAt = 0
function Fn.activatePotion(name)
    local now = os.clock()
    if not toolRemote or now - toolRemoteAt > 5 then
        toolRemote = getToolRemote()
        toolRemoteAt = now
    end
    if not toolRemote then return false end
    local ok = invokeWithTimeout(toolRemote, 8, name)
    return ok
end

function Fn.getPurchaseRemote()
    return Fn.getRemote("ProximityService", "Purchase")
end

function Fn.parseDuration(text)
    local nums = {}
    -- อ่านเลขทศนิยมเป็นก้อนเดียว: "1.5" ต้องเป็น 1.5 ไม่ใช่ 1 กับ 5 (เดิมได้ 65 วิ)
    for n in tostring(text or ""):gmatch("%d+%.?%d*") do
        local v = tonumber((n:gsub("%.$", "")))
        if v then nums[#nums + 1] = v end
    end
    if #nums >= 3 then return nums[1] * 3600 + nums[2] * 60 + nums[3] end
    if #nums == 2 then return nums[1] * 60 + nums[2] end
    return nil
end

function Fn.perkRemaining(name)
    -- TODO(Garnt): เฟรม Perks อาจอยู่ PlayerGui ไม่ใช่ workspace — ยืนยันว่าอยู่ workspace จริง (ถ้าอยู่ PlayerGui ตัวนี้จะอ่านไม่เจอ)
    local perks = workspace:FindFirstChild("Perks")
    if not perks then return nil end
    local frame = perks:FindFirstChild(name)
    if not frame then return nil end
    local lab = frame:FindFirstChild("Duration", true)
    if not lab then return nil end
    return Fn.parseDuration(lab.Text)
end

-- ลองกิน potion: ดูจาก Perks.Duration ว่าเวลารีเซ็ตขึ้นหรือมีผลขึ้นมาใหม่
-- ถ้าไม่มีผลโผล่มา = ของหมด
function Fn.consumePotion(p)
    local ids = Fn.potionIds(p)
    -- อ่านเวลาคงเหลือของทุกชื่อก่อน activate (กัน alias ที่เป็นชื่อเดียวกัน/คนละชื่อ)
    local before = {}
    for _, id in ipairs(ids) do before[id] = Fn.perkRemaining(id) end
    for _, id in ipairs(ids) do
        if Fn.activatePotion(id) then
            task.wait(1.1)
            -- ต้องมีผลขึ้นใหม่จริง: after > 0 และมากกว่า before อย่างชัดเจน
            -- (เดิม after >= before ทำให้ potion หมดแต่ยังมี buff เดิมค้างอยู่ถือว่าสำเร็จ)
            for _, id2 in ipairs(ids) do
                local after = Fn.perkRemaining(id2)
                local b = before[id2]
                if after ~= nil and after > 0 and (b == nil or after > b + 0.5) then
                    return true
                end
            end
        end
    end
    return false
end

local function higherPriorityBusy()
    local af = Addons.forge
    if af and af.isBusy and af.isBusy() then return true end
    local ac = Addons.comet
    if ac and ac.hasComet then
        local ok, v = pcall(ac.hasComet)
        if ok and v then return true end
    end
    local as = Addons.santa
    if as and as.hasGift then
        local ok, v = pcall(as.hasGift)
        if ok and v then return true end
    end
    local ab = Addons.boss
    if ab then
        local ok, v = pcall(function()
            if ab.isBusy and ab.isBusy() then return true end
            if ab.isWarping and ab.isWarping() then return true end
            if ab.shouldRun and ab.shouldRun() then return true end
            return false
        end)
        if ok and v then return true end
    end
    if Addons.dungeonBusy and Addons.dungeonBusy() then return true end
    if Addons.raidBusy and Addons.raidBusy() then return true end
    return false
end

-- นับ potion ที่มีในตัว (Backpack + Character) ก่อนตัดสินใจไปซื้อ
function Fn.countPotionInBag(p)
    local ids = {}
    for _, id in ipairs(Fn.potionIds(p)) do ids[Fn.normName(id)] = true end
    if p.id then ids[Fn.normName(p.id)] = true end
    if p.label then ids[Fn.normName(p.label)] = true end
    local count = 0
    local roots = {}
    local bp = lp:FindFirstChild("Backpack")
    if bp then roots[#roots + 1] = bp end
    if lp.Character then roots[#roots + 1] = lp.Character end
    for _, root in ipairs(roots) do
        local ok, list = pcall(function() return root:GetDescendants() end)
        if ok and type(list) == "table" then
            for _, d in ipairs(list) do
                if d:IsA("Tool") then
                    local key = Fn.normName(d.Name)
                    local match = false
                    for id in pairs(ids) do
                        if key:sub(1, #id) == id then
                            -- กันชื่อซ้อน: MinerPotion1 ไม่แมตช์ MinerPotion10 และ MinerPotionI ไม่แมตช์ MinerPotionII
                            local rest = key:sub(#id + 1)
                            if not rest:match("^%d") and not rest:match("^[ivx]") then match = true; break end
                        end
                    end
                    if match then
                        local n = tonumber(d:GetAttribute("Amount") or d:GetAttribute("Count") or d:GetAttribute("Quantity"))
                        if not n or n < 1 then
                            n = 1
                            local okTxt, txt = pcall(function() return d:FindFirstChild("Amount", true) end)
                            if okTxt and txt and txt:IsA("TextLabel") then
                                local tn = tonumber(tostring(txt.Text):match("(%d+)"))
                                if tn and tn > 0 then n = tn end
                            end
                        end
                        count = count + n
                    end
                end
            end
        end
    end
    return count
end

function Fn.findShop(p)
    local names = Fn.potionIds(p)
    local keySet = {}
    for _, n in ipairs(names) do keySet[Fn.normName(n)] = true end
    local folder = workspace:FindFirstChild("Proximity")
    local model = nil
    if folder then
        for _, n in ipairs(names) do
            model = folder:FindFirstChild(n)
            if model then break end
        end
        if not model then
            for _, c in ipairs(folder:GetChildren()) do
                if keySet[Fn.normName(c.Name)] then model = c; break end
            end
        end
    end
    if not model then
        local ok, found = pcall(function()
            local myChar = lp.Character
            for _, d in ipairs(workspace:GetDescendants()) do
                if d:IsA("Model") or d:IsA("BasePart") then
                    -- ข้ามของของผู้เล่น/เครื่องมือในกระเป๋า (ชื่อซ้ำกับ potion ได้)
                    if d:IsA("Tool") or (myChar and d:IsDescendantOf(myChar)) then
                        -- skip
                    elseif d:IsDescendantOf(lp) then
                        -- skip
                    else
                        local nameOk = false
                        for _, n in ipairs(names) do
                            if d.Name == n or Fn.normName(d.Name) == Fn.normName(n) then nameOk = true; break end
                        end
                        -- ต้องมี ProximityPrompt ด้วย ถึงจะเป็นร้านจริง
                        if nameOk and d:FindFirstChildWhichIsA("ProximityPrompt", true) then
                            return d
                        end
                    end
                end
            end
        end)
        if ok then model = found end
    end
    if not model then return nil, nil, nil end
    local part = model:IsA("BasePart") and model or model.PrimaryPart
    if not part then part = model:FindFirstChildWhichIsA("BasePart", true) end
    local prompt = model:FindFirstChildOfClass("ProximityPrompt")
    if not prompt then prompt = model:FindFirstChildWhichIsA("ProximityPrompt", true) end
    return part, prompt, model.Name
end

local function firePrompt(prompt)
    if not prompt then return false end
    local hold = math.max(0.05, tonumber(prompt.HoldDuration) or 0.05)
    if type(fireproximityprompt) == "function" then
        local ok = pcall(fireproximityprompt, prompt, hold)
        if ok then return true end
    end
    local ok = pcall(function()
        prompt:InputHoldBegin()
        task.wait(hold + 0.05)
        prompt:InputHoldEnd()
    end)
    return ok
end

function Fn.shopAlive()
    return alive and CFG.enabled and farmRunning() and playerAlive() and tripActive
end

function Fn.buyPotion(p)
    local part, prompt, shopName = Fn.findShop(p)
    if not part then
        setStatus("Potion: ไม่เจอร้าน " .. p.label)
        return false
    end
    local ms = Addons.ms
    if not (ms and ms.tweenTo) then return false end
    setStatus("Potion หมด — บินไปซื้อ " .. p.label)
    local ok = ms.tweenTo(part.Position, 5, 25, Fn.shopAlive)
    if not ok then return false end
    setStatus(("Potion: ซื้อ %s x%d"):format(p.label, CFG.buyCount))
    -- ชื่อ id ที่จะลอง: ชื่อ model ร้านจริงก่อน แล้วตามด้วยชื่อในรายการ
    local tryIds, seenId = {}, {}
    local function addId(id)
        if type(id) == "string" and id ~= "" and not seenId[id] then
            seenId[id] = true
            tryIds[#tryIds + 1] = id
        end
    end
    addId(shopName)
    for _, id in ipairs(Fn.potionIds(p)) do addId(id) end
    -- วิธีหลัก: เรียก remote ซื้อของร้านโดยตรง (ProximityService.RF.Purchase)
    -- เช็คผลจริงจากจำนวน potion ในกระเป๋าหลังเรียก (ไม่เชื่อค่า return อย่างเดียว)
    local bagBefore = Fn.countPotionInBag(p)
    local function boughtNow()
        return Fn.countPotionInBag(p) > bagBefore
    end
    local purchase = Fn.getPurchaseRemote()
    local function callPurchase(args)
        invokeWithTimeout(purchase, 8, table.unpack(args))
        task.wait(0.8)
        local gained = boughtNow()
        return gained
    end
    if purchase then
        local n = math.max(1, math.floor(tonumber(CFG.buyCount) or 1))
        for _, id in ipairs(tryIds) do
            if boughtNow() then return true end
            if not (alive and CFG.enabled and farmRunning()) then return false end
            if callPurchase({ id, n }) then return true end
            if not (alive and CFG.enabled and farmRunning()) then return false end
            if callPurchase({ id }) then return true end
        end
    end
    if boughtNow() then return true end
    -- สำรอง: ยิง ProximityPrompt ที่ร้านทีละชิ้น (ยิงจริงจนของเข้าตัว)
    if not prompt then
        print("[AutoPotion] no prompt found for " .. p.label)
        setStatus("Potion: ไม่เจอปุ่มร้าน " .. p.label)
        return false
    end
    local fired = 0
    for _ = 1, math.max(1, math.floor(tonumber(CFG.buyCount) or 1)) do
        if not (alive and CFG.enabled and farmRunning()) then break end
        local _, pr = Fn.findShop(p)
        prompt = pr or prompt
        local okF = firePrompt(prompt)
        if okF then fired = fired + 1 end
        task.wait(0.6)
        if boughtNow() then return true end
    end
    print(("[AutoPotion] buy FAILED for %s fired=%d bag=%d"):format(
        p.label, fired, Fn.countPotionInBag(p)))
    return boughtNow()
end

function Fn.returnToFarm(startPos)
    local ms = Addons.ms
    if not (startPos and ms and ms.tweenTo) then return end
    setStatus("Potion: กลับไป farm ต่อ")
    ms.tweenTo(startPos, 4, 25, Fn.shopAlive)
end

local function cycle()
    if sellRunning then return false end
    if higherPriorityBusy() then return false end
    local missing = {}
    for _, p in ipairs(POTIONS) do
        if not (alive and CFG.enabled and farmRunning()) then return false end
        if not Fn.consumePotion(p) then
            -- เช็คในตัวก่อน: ยังมี potion อยู่ในกระเป๋า = ไม่ต้องไปซื้อ
            local bag = Fn.countPotionInBag(p)
            if bag > 0 then
                setStatus(("Potion: ในตัวมี %s x%d (ยังกินไม่ได้)"):format(p.label, bag))
                if CFG.debug then print(("[AutoPotion] %s in bag x%d -> skip buying"):format(p.label, bag)) end
            else
                missing[#missing + 1] = p
            end
        end
    end
    if #missing == 0 then
        setStatus("Potion: กินแล้ว")
        return true
    end
    if higherPriorityBusy() then return false end
    tripActive = true
    local root = hrp()
    local startPos = root and root.Position
    for _, p in ipairs(missing) do
        if not (alive and CFG.enabled and farmRunning()) then break end
        -- เช็คในตัวอีกครั้งก่อนซื้อ (อาจมีเพื่อนเติม/ของเข้าช่องระหว่างทาง)
        if Fn.countPotionInBag(p) > 0 then
            pcall(Fn.consumePotion, p)
        elseif Fn.buyPotion(p) then
            pcall(Fn.consumePotion, p)
        end
    end
    if startPos and alive and CFG.enabled and farmRunning() then
        Fn.returnToFarm(startPos)
    end
    tripActive = false
    return true
end

task.spawn(function()
    local nextAt = 0
    local wasRunning = false
    while alive do
        if not CFG.enabled or not farmRunning() then
            wasRunning = false
            tripActive = false
            nextAt = 0
            task.wait(0.2)
        else
            local now = os.clock()
            if not wasRunning then
                wasRunning = true
                nextAt = now -- เช็คทันทีตอนเริ่ม farm ครั้งแรก
            end
            if now >= nextAt then
                local ok, res = pcall(cycle)
                tripActive = false
                if not ok then
                    setStatus("Potion error: " .. tostring(res))
                    if CFG.debug then print("[AutoPotion] error: " .. tostring(res)) end
                    nextAt = os.clock() + 10
                elseif res then
                    nextAt = os.clock() + CFG.intervalMin * 60
                else
                    nextAt = os.clock() + 15 -- ถูกบล็อก/ยังซื้อไม่ได้ ลองใหม่ใน 15 วิ (กันหยุด farm ถี่)
                end
            else
                task.wait(0.25)
            end
        end
    end
end)

Addons.potion = {
    stop = function()
        alive = false
        tripActive = false
    end,
    getEnabled = function()
        return CFG.enabled
    end,
    setEnabled = function(v)
        CFG.enabled = v and true or false
        if not CFG.enabled then setStatus("Potion: ปิด / off") end
        saveConfig()
        syncUI()
    end,
    getInterval = function()
        return CFG.intervalMin
    end,
    setInterval = function(v)
        CFG.intervalMin = math.clamp(math.floor(tonumber(v) or CFG.intervalMin), 1, 5)
        saveConfig()
        syncUI()
    end,
    getBuyCount = function()
        return CFG.buyCount
    end,
    setBuyCount = function(v)
        CFG.buyCount = math.clamp(math.floor(tonumber(v) or CFG.buyCount), 1, 10)
        saveConfig()
        syncUI()
    end,
    isBusy = function()
        return tripActive
    end,
    getStatus = function()
        return statusText
    end,
}
task.defer(syncUI)

end)()

Boot.advance(90)
-- 5) AUTO FORGE (100% Masterwork)
-- ============================================================

;(function()
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local lp = Players.LocalPlayer

local okSellVIM, SellVIM = pcall(function() return game:GetService("VirtualInputManager") end)
if not okSellVIM then SellVIM = nil end

local guiShown = Addons.gameUi.guiShown

local findClickableButton = Addons.gameUi.findClickableButton

local guiSignalClick = Addons.gameUi.guiSignalClick

local guiClick = Addons.gameUi.guiClick

local CFG = {
    enabled = false,     -- เริ่มปิดก่อน
    itemType = "Weapon", -- Weapon / Armor / Golem
    oresPerForge = 4,    -- จำนวนแร่ต่อครั้ง 3-10
    perfect = true,      -- เล่นมินิเกม Melt/Pour/Hammer เป๊ะ 100%
    doMelt = true,       -- เปิด/ปิด Auto Melt
    doPour = true,       -- เปิด/ปิด Auto Pour
    doMold = true,       -- เปิด/ปิด Auto ทุบ Mold
    doHammer = true,     -- เปิด/ปิด Auto Hammer (โน้ต + SwordGlow)
    doAccept = true,     -- เปิด/ปิด Auto กด Accept
    selectedOres = {},   -- แร่ที่เลือกใช้ forge (ว่าง = ใช้ทั้งหมดที่มี)
    debug = false,
}

Addons.cfg.forge = CFG

local function saveConfig()
    if Addons.save then Addons.save() end
end

local function loadConfig()
    local data = Addons.readSection("forge")
    if not data then return end
    for k, v in pairs(data) do
        if CFG[k] ~= nil and type(v) == type(CFG[k]) then CFG[k] = v end
    end
end

loadConfig()
CFG.itemType = (CFG.itemType == "Armor" or CFG.itemType == "Golem") and CFG.itemType or "Weapon"
CFG.oresPerForge = math.clamp(math.floor(tonumber(CFG.oresPerForge) or 4), 3, 10)

local alive = true
local busy = false
local forgeRenderConn = nil
local statusText = "Forge: พร้อม"
local crafted = 0
local failed = 0
local hookedModules = {}
local hookedInfo = {} -- เก็บข้อมูลย้อนกลับของแต่ละ hook ไว้คืนค่าตอน stop
local clickedNotes = {}
local nextHookAt = 0
local lastSword = nil
local lastPhase = nil
local hammerClickAt = 0

local knownOres = {}
for _, n in ipairs(WIKI_ORES) do knownOres[Fn.oreNameKey(n)] = true end
function Fn.isKnownOre(name)
    return oreRarity[name] ~= nil or knownOres[Fn.oreNameKey(name)] == true
end

local function farmRunning()
    local ms = Addons.ms
    return ms ~= nil and ms.isRunning ~= nil and ms.isRunning() == true
end

local function log(msg)
    print("[ForgeMS][AutoForge] " .. tostring(msg))
    Fn.logToFile("[Forge] " .. tostring(msg))
end

local lastOnceMsg = ""
function Fn.logOnce(msg)
    if msg ~= lastOnceMsg then
        lastOnceMsg = msg
        log(msg)
    end
end

function Fn.recipeText(recipe)
    local parts = {}
    for k, v in pairs(recipe or {}) do parts[#parts + 1] = tostring(k) .. " x" .. tostring(v) end
    table.sort(parts)
    return table.concat(parts, ", ")
end

local function setStatus(s)
    statusText = s
    if CFG.debug then log(s) end
    local ms = Addons.ms
    if ms and ms.setStatus then pcall(ms.setStatus, s) end
end

local function syncUI()
    local ms = Addons.ms
    if ms and ms.refreshUI then pcall(ms.refreshUI) end
end

function Fn.charParts(): (any, any, any)
    local c = lp.Character
    if not c then return nil, nil, nil end
    return c, c:FindFirstChild("HumanoidRootPart"), c:FindFirstChildOfClass("Humanoid")
end

local function playerAlive()
    local _, _, hum = Fn.charParts()
    return hum ~= nil and hum.Health > 0
end

local function active()
    return alive and CFG.enabled and farmRunning() and playerAlive()
end

function Fn.serviceRF(service, name)
    return Fn.getRemote(service, name)
end

function Fn.forgeGui()
    local pg = lp:FindFirstChildOfClass("PlayerGui")
    return pg and pg:FindFirstChild("Forge")
end

function Fn.findIn(root, name, class, visibleOnly)
    if not root then return nil end
    for _, d in ipairs(root:GetDescendants()) do
        if d.Name == name and (not class or d:IsA(class)) and (not visibleOnly or guiShown(d)) then
            return d
        end
    end
    return nil
end

function Fn.forgeMainButton(root)
    root = root or Fn.forgeGui()
    if not root then return nil end
    for _, d in ipairs(root:GetDescendants()) do
        if d:IsA("GuiButton") and d.Name == "Forge" then
            local title = d:FindFirstChild("Title", true)
            local txt = title and tostring(title.Text or "") or (d:IsA("TextButton") and tostring(d.Text or "") or "")
            if txt == "" or txt:upper():find("FORGE", 1, true) then return d end
        end
    end
    for _, d in ipairs(root:GetDescendants()) do
        if d:IsA("GuiButton") and guiShown(d) then
            local title = d:FindFirstChild("Title", true)
            local txt = title and tostring(title.Text or "") or (d:IsA("TextButton") and tostring(d.Text or "") or "")
            if txt:upper():find("FORGE", 1, true) then return d end
        end
    end
    return nil
end

function Fn.isForgeUiOpen(fg)
    fg = fg or Fn.forgeGui()
    if not fg then return false, nil end
    if fg:IsA("ScreenGui") and fg.Enabled == false then return false, nil end
    local btn = Fn.forgeMainButton(fg)
    if btn and guiShown(btn) then return true, "button" end
    for _, d in ipairs(fg:GetDescendants()) do
        if (d.Name == "Ores" or d.Name == "ItemTypes") and d:IsA("GuiObject") and guiShown(d) then
            return true, d.Name
        end
    end
    return false, nil
end

local esCache, esCacheAt = nil, 0
function Fn.endScreen()
    local now = os.clock()
    -- จำผลสั้นๆ 0.2 วิ: RenderStepped เรียกทุกเฟรม เดิมต้องไล่หาทั้ง GUI ทุกครั้ง
    if esCache and esCache.Parent and guiShown(esCache) and now - esCacheAt < 0.2 then return esCache end
    esCache, esCacheAt = nil, now
    local fg = Fn.forgeGui()
    if not fg then return nil end
    local es = fg:FindFirstChild("EndScreen") or Fn.findIn(fg, "EndScreen")
    if es and guiShown(es) then
        esCache = es
        return es
    end
    return nil
end

function Fn.minigameVisible()
    local fg = Fn.forgeGui()
    if not fg then return nil end
    for _, n in ipairs({ "MeltMinigame", "PourMinigame", "HammerMinigame" }) do
        local f = fg:FindFirstChild(n) or Fn.findIn(fg, n)
        if f and guiShown(f) then return n end
    end
    return nil
end

function Fn.forgeStation(): (any, any, any)
    local prox = workspace:FindFirstChild("Proximity")
    local model = prox and prox:FindFirstChild("Forge")
    if not model and prox then
        for _, c in ipairs(prox:GetChildren()) do
            local low = tostring(c.Name):lower()
            -- ข้าม名前ที่มีคำว่า frost ด้วย กันไปจับ Frostforge แทนเตาหลอมหลัก
            if low:find("forge", 1, true) and not low:find("abyss", 1, true) and not low:find("frost", 1, true) then model = c; break end
        end
    end
    if not model then return nil end
    local part = model:IsA("BasePart") and model or model.PrimaryPart
    if not part then part = model:FindFirstChildWhichIsA("BasePart", true) end
    local prompt = model:FindFirstChildOfClass("ProximityPrompt")
    if not prompt then prompt = model:FindFirstChildWhichIsA("ProximityPrompt", true) end
    return model, part, prompt
end

local function firePrompt(prompt)
    if not prompt then return false end
    if type(fireproximityprompt) == "function" then
        local ok = pcall(fireproximityprompt, prompt)
        if ok then return true end
    end
    return pcall(function()
        prompt:InputHoldBegin()
        task.wait(0.05)
        prompt:InputHoldEnd()
    end)
end

function Fn.openForge(stopCheck)
    log("step 1: open forge UI")
    if Fn.minigameVisible() or Fn.endScreen() then
        log("forge already in minigame/EndScreen")
        return true, "in_progress"
    end
    local fg = Fn.forgeGui()
    local isOpen, openKind = Fn.isForgeUiOpen(fg)
    if isOpen then
        log("forge UI is already open (" .. tostring(openKind) .. ")")
        return true, "already_open"
    end
    local model, part, prompt = Fn.forgeStation()
    if not part or not model then
        log("forge station NOT found in workspace.Proximity")
        setStatus("Forge: ไม่เจอเตา forge")
        return false
    end
    log(("station found name=%s prompt=%s"):format(tostring(model.Name), prompt and prompt.ClassName or "none"))
    local ms = Addons.ms
    if not (ms and ms.tweenTo) then
        log("tweenTo API missing (Addons.ms)")
        return false
    end
    local _, root = Fn.charParts()
    if root and (root.Position - part.Position).Magnitude > 10 then
        log(("flying to station dist=%.1f"):format((root.Position - part.Position).Magnitude))
        setStatus("Forge: บินไปเตา forge")
        if not ms.tweenTo(part.Position, 4, 25, stopCheck) then
            log("tween to forge station failed/aborted")
            return false
        end
        log("arrived near forge station")
    end
    local promptOk = firePrompt(prompt)
    log("fireProximityPrompt -> " .. (promptOk and "sent" or "failed/none"))
    local t0 = os.clock()
    local remoteTried = false
    local via = "prompt"
    while os.clock() - t0 < 4 do
        if not stopCheck() then
            log("open forge aborted (feature off/dead)")
            return false
        end
        if Fn.minigameVisible() or Fn.endScreen() then
            log(("forge entered minigame/EndScreen via %s (%.2fs)"):format(via, os.clock() - t0))
            return true, "in_progress"
        end
        local g = Fn.forgeGui()
        local openedNow, openWhy = Fn.isForgeUiOpen(g)
        if openedNow then
            log(("forge UI opened via %s (%s, %.2fs)"):format(via, tostring(openWhy), os.clock() - t0))
            return true, via
        end
        if not remoteTried and os.clock() - t0 > 1.2 then
            remoteTried = true
            via = "remote"
            local proxRF = Fn.serviceRF("ProximityService", "Forge")
            if proxRF then
                log("trying ProximityService.RF.Forge fallback")
                local ok, res = invokeWithTimeout(proxRF, 8, model)
                log(("ProximityService.RF.Forge -> ok=%s result=%s"):format(tostring(ok), tostring(res)))
            else
                log("ProximityService.RF.Forge remote NOT found")
            end
        end
        task.wait(0.1)
    end
    local gDump = Fn.forgeGui()
    local visList = {}
    if gDump then
        for _, c in ipairs(gDump:GetChildren()) do
            if c:IsA("GuiObject") and c.Visible then visList[#visList + 1] = c.Name end
        end
    end
    log(("forge UI did NOT open within 4s (ForgeGui=%s, Enabled=%s, visible=%s)"):format(
        gDump and "found" or "nil",
        tostring(gDump and gDump:IsA("ScreenGui") and gDump.Enabled),
        #visList > 0 and table.concat(visList, ",") or "none"
    ))
    return false
end

function Fn.selectItemType(kind)
    local fg = Fn.forgeGui()
    if not fg then
        log("selectItemType: forge UI missing")
        return false
    end
    local btn
    local folder = Fn.findIn(fg, "ItemTypes")
    if folder then
        for _, c in ipairs(folder:GetChildren()) do
            if c.Name == kind then btn = c; break end
        end
    end
    if not btn then
        for _, d in ipairs(fg:GetDescendants()) do
            if d:IsA("GuiButton") and d.Name == kind and guiShown(d) then btn = d; break end
        end
    end
    if not btn then
        log("item type button NOT found: " .. tostring(kind))
        return false
    end
    local lock = btn:FindFirstChild("Locked")
    if lock and guiShown(lock) then
        log(("item type %s is LOCKED"):format(tostring(kind)))
        return false
    end
    local sig = guiSignalClick(btn)
    local okClick = sig or guiClick(btn)
    log(("item type %s clicked via %s"):format(tostring(kind), sig and "signal" or (okClick and "VIM" or "failed")))
    task.wait(0.1)
    return okClick and true or false
end

function Fn.forgeOreCards(fg)
    fg = fg or Fn.forgeGui()
    if not fg then return {} end
    local list
    for _, d in ipairs(fg:GetDescendants()) do
        if d.Name == "Ores" and d:IsA("GuiObject") and guiShown(d) and (d:IsA("ScrollingFrame") or d:IsA("Frame") or d:FindFirstChild("ItemName", true)) then
            list = d; break
        end
    end
    if not list then return {} end
    local container = list:FindFirstChild("TemplateParent") or list
    local cards = {}
    for _, c in ipairs(container:GetChildren()) do
        if c:IsA("GuiObject") then
            local nameObj = c:FindFirstChild("ItemName", true)
            if nameObj then
                local nm = Fn.cleanOreName(nameObj.Text)
                local qObj = c:FindFirstChild("Quantity", true)
                local qty = tonumber(qObj and tostring(qObj.Text):match("(%d+)") or "") or 1
                if nm ~= "" and nm ~= "Empty" then
                    cards[#cards + 1] = { card = c, name = nm, count = math.max(1, qty) }
                end
            end
        end
    end
    return cards
end

function Fn.readOrePool()
    local pool, seen = {}, {}
    local function add(nm, cnt)
        nm = Fn.cleanOreName(nm or "")
        cnt = math.floor(tonumber(cnt) or 0)
        if nm == "" or cnt < 1 or not Fn.isKnownOre(nm) then return end
        local e = seen[nm]
        if e then
            if cnt > e.count then e.count = cnt end
            return
        end
        e = { name = nm, count = cnt }
        seen[nm] = e
        pool[#pool + 1] = e
    end
    pcall(function()
        for _, it in ipairs(stash.read()) do
            if it.name then add(it.name, it.count) end
        end
    end)
    pcall(function()
        for _, c in ipairs(Fn.forgeOreCards()) do add(c.name, c.count) end
    end)
    return pool
end

function Fn.buildRecipe()
    local pool = Fn.readOrePool()
    if #pool == 0 then return nil end
    local wantedKeys = {}
    local hasFilter = false
    if type(CFG.selectedOres) == "table" then
        for k, v in pairs(CFG.selectedOres) do
            local name = (type(k) == "number") and v or (v and k or nil)
            if type(name) == "string" and name ~= "" then
                wantedKeys[Fn.oreNameKey(name)] = true
                hasFilter = true
            end
        end
    end
    if hasFilter then
        local filtered = {}
        for _, p in ipairs(pool) do
            if wantedKeys[Fn.oreNameKey(p.name)] then
                filtered[#filtered + 1] = p
            end
        end
        pool = filtered
        if #pool == 0 then return nil end
    end
    local isGolem = (CFG.itemType == "Golem")
    local function rarityRank(p)
        local r = oreRarity[p.name]
        if not r then return 0 end
        r = tostring(r):lower()
        if r == "exotic" then r = "exotix" end
        for i, rn in ipairs(SELL_RARITIES) do
            if rn:lower() == r then return i end
        end
        return 0
    end
    if isGolem then
        -- Golem: เอาแร่ rarity สูงสุดก่อน, ใช้ไม่เกิน 3 ชนิด เพื่อให้ตัวแรก (rarity สูงสุด) เป็นตัวหลักคุม rarity ของ golem
        table.sort(pool, function(a, b)
            local ra, rb = rarityRank(a), rarityRank(b)
            if ra ~= rb then return ra > rb end
            return a.count > b.count
        end)
    else
        table.sort(pool, function(a, b) return a.count > b.count end)
    end
    local minWant = isGolem and 10 or 3
    local want = math.clamp(math.floor(tonumber(CFG.oresPerForge) or 4), minWant, 10)
    local types = math.min(isGolem and 3 or 4, #pool)
    local recipe = {}
    local total = 0
    local guard = 0
    while total < want and guard < 200 do
        guard = guard + 1
        local picked = false
        for i = 1, types do
            if total >= want then break end
            local p = pool[i]
            local have = recipe[p.name] or 0
            if have < p.count then
                recipe[p.name] = have + 1
                total = total + 1
                picked = true
            end
        end
        if not picked then break end
    end
    if total < minWant then
        log(("not enough ores: pool=%d total=%d (need >=%d)"):format(#pool, total, minWant))
        return nil
    end
    log(("recipe ready: type=%s | ores=%s | pool=%d"):format(CFG.itemType, Fn.recipeText(recipe), #pool))
    return recipe, total
end

function Fn.waitForForgeStart(timeout)
    local t0 = os.clock()
    while os.clock() - t0 < (timeout or 1.5) do
        if not active() then return nil end
        local mg = Fn.minigameVisible()
        if mg then return mg end
        if Fn.endScreen() then return "EndScreen" end
        task.wait(0.06)
    end
    return nil
end

function Fn.clickForgeByUi(recipe)
    log("fallback: start forge via UI clicks")
    local fg = Fn.forgeGui()
    if not fg then
        log("UI fallback: forge UI missing")
        return false
    end
    local okSel, selRes = pcall(Fn.selectItemType, CFG.itemType)
    if not (okSel and selRes) then
        log("UI fallback: cannot select item type " .. tostring(CFG.itemType) .. " -> abort")
        return false
    end
    task.wait(0.1)
    local oreCards = Fn.forgeOreCards(fg)
    local cards = {}
    for _, c in ipairs(oreCards) do cards[c.name] = c end
    log(("UI ore cards visible: %d"):format(#oreCards))
    for name, cnt in pairs(recipe) do
        local c = cards[name]
        if c then
            local btn = findClickableButton(c.card)
            local clicks = 0
            for _ = 1, cnt do
                if btn then
                    if not guiSignalClick(btn) then guiClick(btn) end
                    clicks = clicks + 1
                end
                task.wait(0.05)
            end
            log(("UI ore %s clicked x%d (card count=%d, button=%s)"):format(tostring(name), clicks, c.count, btn and btn.ClassName or "none"))
        else
            log("UI ore card NOT found: " .. tostring(name))
        end
    end
    task.wait(0.15)
    local btn = Fn.forgeMainButton(fg)
    if not btn or not guiShown(btn) then
        log("UI fallback: FORGE! button not visible")
        return false
    end
    local sig = guiSignalClick(btn)
    local okClick = sig or guiClick(btn)
    log(("FORGE! button clicked via %s"):format(sig and "signal" or (okClick and "VIM" or "failed")))
    local seen = Fn.waitForForgeStart(2)
    if seen then
        log("UI start SUCCESS, detected phase: " .. tostring(seen))
        return true, "ui"
    end
    log("UI start produced no minigame/EndScreen within 2s")
    return false
end

function Fn.tryRemoteStart(recipe)
    log(("step 3: start forge via remote | type=%s | ores=%s"):format(CFG.itemType, Fn.recipeText(recipe)))
    local seqRF = Fn.serviceRF("ForgeService", "ChangeSequence")
    local startRF = Fn.serviceRF("ForgeService", "StartForge")
    log(("remotes: ForgeService.RF.StartForge=%s ChangeSequence=%s"):format(startRF and "found" or "NOT FOUND", seqRF and "found" or "NOT FOUND"))
    if not seqRF then return false end
    local model = Fn.forgeStation()
    if startRF then
        local ok, res = invokeWithTimeout(startRF, 8, model)
        log(("StartForge(%s) -> ok=%s result=%s"):format(tostring(model and model.Name or "nil"), tostring(ok), tostring(res)))
        task.wait(0.1)
    end
    if not active() then return false end
    local payload = { ItemType = CFG.itemType, Ores = recipe }
    local ok, res = invokeWithTimeout(seqRF, 8, "Melt", payload)
    log(("ChangeSequence('Melt') -> ok=%s result=%s"):format(tostring(ok), tostring(res)))
    if not ok then return false end
    local seen = Fn.waitForForgeStart(1.5)
    if seen then
        log("remote start SUCCESS, detected phase: " .. tostring(seen))
        return true, "remote"
    end
    log("remote start produced no minigame/EndScreen within 1.5s")
    return false
end

function Fn.findMinigameModules()
    local out = {}
    for _, d in ipairs(RS:GetDescendants()) do
        if d:IsA("ModuleScript") then
            local n = string.lower(d.Name)
            if n:find("meltminigame", 1, true) or n:find("pourminigame", 1, true) then
                out[#out + 1] = d
            end
        end
    end
    return out
end

function Fn.minigamePerfectResult(modName, data, phase)
    -- แบบชัวร์ (ตรงกับสคริปต์อ้างอิงที่ได้ 100%): รอจนครบ RequiredTime แล้วคืน server time ตอนจบ (StartTime + RequiredTime)
    local startTime = tonumber(data and data.StartTime) or workspace:GetServerTimeNow()
    local req = tonumber(data and data.RequiredTime) or 0
    local t0 = os.clock()
    log(("minigame %s.Start [%s]: StartTime=%.3f RequiredTime=%.3f -> waiting"):format(tostring(modName), tostring(phase), startTime, req))
    task.wait(req)
    local ret = startTime + req
    log(("minigame %s.Start [%s]: return=%.3f target=%.3f wall=%.2fs"):format(
        tostring(modName), tostring(phase), ret, req, os.clock() - t0))
    return ret
end

-- คืน Start เดิมของ mod หลอม/เท ให้เกม (เรียกตอน stop กัน hook ค้าง)
function Fn.restorePerfectHooks()
    for modKey, info in pairs(hookedInfo) do
        local restored = true
        if info.kind == "table" then
            if info.tbl.Start == info.wrapper then info.tbl.Start = info.old end
        elseif info.kind == "hookfunction" then
            local ok = false
            if type(restorefunction) == "function" then
                ok = pcall(restorefunction, info.target)
            end
            if not ok and type(hookfunction) == "function" then
                ok = pcall(hookfunction, info.target, info.original)
            end
            restored = ok
            if not restored then log("restore hook failed: " .. tostring(modKey)) end
        end
        if restored then
            hookedModules[modKey] = nil
            hookedModules[info.mod] = nil
            hookedInfo[modKey] = nil
        end
    end
end

function Fn.installPerfectHooks()
    if not CFG.perfect then
        Fn.logOnce("perfect mode OFF (hooks skipped)")
        return
    end
    local mods = Fn.findMinigameModules()
    if #mods == 0 then
        Fn.logOnce("Melt/Pour minigame modules not found yet (hooks not installed)")
        return
    end
    for _, mod in ipairs(mods) do
        if not hookedModules[mod] then
            local ok, tbl = pcall(require, mod)
            if ok and type(tbl) == "table" then
                local keys = {}
                for k, v in pairs(tbl) do if type(v) == "function" then keys[#keys + 1] = k end end
                log(("minigame module %s keys: %s"):format(mod.Name, table.concat(keys, ", ")))
                local target = rawget(tbl, "Start")
                if type(target) ~= "function" then target = tbl.Start end
                local modLow = string.lower(mod.Name)
                local isMelt = modLow:find("melt", 1, true) ~= nil
                local isPour = modLow:find("pour", 1, true) ~= nil
                local modKey = mod:GetFullName() .. ".Start"
                if type(target) == "function" and not hookedModules[modKey] then
                    local original: any = nil
                    local hooked = false
                    if type(hookfunction) == "function" then
                        local okH, orig = pcall(function()
                            return hookfunction(target, function(...)
                                local args = {...}
                                local data = args[2]
                                if type(data) ~= "table" or type(data.RequiredTime) ~= "number" then
                                    data = args[1]
                                end
                                local stageOn = (isMelt and CFG.doMelt) or (isPour and CFG.doPour) or (not isMelt and not isPour)
                                if not (alive and CFG.enabled and farmRunning() and CFG.perfect and stageOn) then
                                    if original then return original(...) end
                                    return target(...)
                                end
                                if type(data) ~= "table" or type(data.RequiredTime) ~= "number" then
                                    if original then return original(...) end
                                    return target(...)
                                end
                                return Fn.minigamePerfectResult(mod.Name, data, isMelt and "melt" or "pour")
                            end)
                        end)
                        if okH then
                            original = orig
                            hooked = true
                            hookedModules[modKey] = true
                            hookedModules[mod] = true
                            hookedInfo[modKey] = { kind = "hookfunction", target = target, original = orig, mod = mod }
                            log("hooked " .. mod.Name .. ".Start via hookfunction")
                        else
                            log("hookfunction failed for " .. mod.Name .. ": " .. tostring(orig))
                        end
                    end
                    if not hooked then
                        local old = target
                        local wrapper
                        wrapper = function(...)
                            local args = {...}
                            local data = args[2]
                            if type(data) ~= "table" or type(data.RequiredTime) ~= "number" then data = args[1] end
                            local stageOn = (isMelt and CFG.doMelt) or (isPour and CFG.doPour) or (not isMelt and not isPour)
                            if not (alive and CFG.enabled and farmRunning() and CFG.perfect and stageOn) then return old(...) end
                            if type(data) ~= "table" or type(data.RequiredTime) ~= "number" then return old(...) end
                            return Fn.minigamePerfectResult(mod.Name, data, isMelt and "melt" or "pour")
                        end
                        tbl.Start = wrapper
                        hookedModules[modKey] = true
                        hookedModules[mod] = true
                        hookedInfo[modKey] = { kind = "table", tbl = tbl, old = old, wrapper = wrapper, mod = mod }
                        log("hooked " .. mod.Name .. ".Start via table replacement")
                    end
                else
                    hookedModules[modKey] = true
                    hookedModules[mod] = true
                    Fn.logOnce("no Start function in " .. mod.Name)
                end
            else
                log("failed to load " .. tostring(mod.Name) .. ": " .. tostring(tbl))
            end
        end
    end
end

local PERFECT_MIN_RATIO = 0.95 -- Perfect zone: วงในใกล้/เท่าวงนอก (ratio >= 0.95)
local lastHammerGrade = nil

function Fn.hammerFire(btn)
    if not alive or not btn or not btn.Parent then return false end
    local ok = false
    pcall(function() ok = guiSignalClick(btn) end)
    if not ok then
        -- ยิงทุกวิธีก่อน (firesignal/getconnections/VIM) ให้แน่ใจว่าติด
        pcall(function()
            if firesignal then pcall(firesignal, btn.MouseButton1Click) end
        end)
        if getconnections then
            pcall(function()
                for _, c in ipairs(getconnections(btn.MouseButton1Click)) do (c :: any):Fire() end
            end)
        end
        pcall(function() ok = guiClick(btn, false) end)
    end
    return ok
end

function Fn.hammerClickNote(btn)
    clickedNotes[btn] = true
    local ok = Fn.hammerFire(btn)
    -- ยิงซ้ำเฉพาะตอนคลิกแรกไม่ติด (เดิมยิงซ้ำเสมอจนอาจโดน note อื่น/ข้ามจังหวะ)
    if ok then return 1 end
    task.spawn(function()
        for i = 1, 4 do
            task.wait(0.03)
            if not (alive and CFG.enabled and farmRunning() and CFG.perfect and CFG.doHammer) then return end
            if not btn.Parent then return end
            Fn.hammerFire(btn)
            log(("hammer retry click #%d (note still alive)"):format(i))
        end
    end)
    return 0
end

function Fn.logHammerGrade(layout)
    task.defer(function()
        task.wait(0.06)
        if not layout or not layout.Parent then return end
        for _, d in ipairs(layout:GetDescendants()) do
            if d:IsA("TextLabel") and guiShown(d) then
                local t = tostring(d.Text or "")
                local tl = string.lower(t)
                if tl == "perfect" or tl == "great" or tl == "good" or tl == "ok" or tl == "bad" then
                    if lastHammerGrade ~= t then
                        lastHammerGrade = t
                        log("hammer grade: " .. t)
                    end
                    return
                end
            end
        end
    end)
end

-- จำตำแหน่ง HammerMinigame ไว้ ไม่ต้องไล่ทั้ง GUI ทุกเฟรม
local hammerLayoutRef, hammerLayoutAt = nil, -math.huge
function Fn.hammerLayout(fg)
    local now = os.clock()
    if hammerLayoutRef and hammerLayoutRef.Parent and now - hammerLayoutAt < 0.5 then return hammerLayoutRef end
    if now - hammerLayoutAt < 0.5 then
        -- เพิ่งหาไม่เจอหรือตัวเดิมหายไป: รอ 0.5 วิค่อยหาใหม่
        if hammerLayoutRef and not hammerLayoutRef.Parent then hammerLayoutRef = nil end
        return hammerLayoutRef and hammerLayoutRef.Parent and hammerLayoutRef or nil
    end
    hammerLayoutAt = now
    hammerLayoutRef = fg:FindFirstChild("HammerMinigame") or Fn.findIn(fg, "HammerMinigame")
    return hammerLayoutRef
end

function Fn.hammerPulse()
    if not (alive and CFG.enabled and farmRunning() and CFG.perfect and CFG.doHammer) then return end
    local fg = Fn.forgeGui()
    if not fg then return end
    local layout = Fn.hammerLayout(fg)
    if not layout or not guiShown(layout) then
        lastHammerGrade = nil
        return
    end
    for _, child in ipairs(layout:GetDescendants()) do
        if child:IsA("GuiButton") and not clickedNotes[child] then
            local frame = child:FindFirstChild("Frame")
            if not frame then
                for _, d in ipairs(child:GetDescendants()) do
                    if d.Name == "Frame" and d:FindFirstChild("Circle") then frame = d; break end
                end
            end
            local circle = frame and frame:FindFirstChild("Circle")
            if frame and circle and circle:IsA("GuiObject") then
                local cs, fs = (circle :: any).Size, (frame :: any).Size
                local sx, sy = cs.X.Scale, cs.Y.Scale
                local fx, fy = fs.X.Scale, fs.Y.Scale
                -- Perfect: วงในต้องไม่เป็น 0, ไม่ใหญ่กว่าวงนอก, และใกล้/เท่าวงนอกทั้งสองแกน
                if sx > 0 and sy > 0 and fx > 0 and fy > 0
                    and sx <= fx and sy <= fy
                    and (sx / fx) >= PERFECT_MIN_RATIO and (sy / fy) >= PERFECT_MIN_RATIO then
                    local fired = Fn.hammerClickNote(child)
                    local ratio = math.min(sx / fx, sy / fy)
                    if lastHammerGrade == nil then
                        log(("hammer click ratio=%.3f (circle=%.2f/%.2f frame=%.2f/%.2f) fired=%d"):format(ratio, sx, sy, fx, fy, fired))
                    end
                    Fn.logHammerGrade(layout)
                end
            end
        end
    end
    for obj in pairs(clickedNotes) do
        if not obj.Parent then clickedNotes[obj] = nil end
    end
end

function Fn.screenClickPart(part)
    if Fn.endScreen() then return false, "endscreen" end
    local cam = workspace.CurrentCamera
    if not (part and cam and SellVIM) then return false, "no cam/vim" end
    local sp, onScreen = cam:WorldToViewportPoint(part.Position)
    if not onScreen then return false, "offscreen" end
    local x, y = math.floor(sp.X), math.floor(sp.Y)
    pcall(function() game:GetService("VirtualUser"):MoveMouse(Vector2.new(x, y)) end)
    task.wait(0.01)
    local ok = pcall(function() SellVIM:SendMouseButtonEvent(x, y, 0, true, game, 0) end)
    task.wait(0.02)
    pcall(function() SellVIM:SendMouseButtonEvent(x, y, 0, false, game, 0) end)
    pcall(function() game:GetService("VirtualUser"):ClickButton1(Vector2.new(x, y)) end)
    return ok, ("x=%d,y=%d"):format(x, y)
end

function Fn.pickPart(model)
    if model:IsA("BasePart") then return model end
    local best = model.PrimaryPart
    if not best then
        for _, d in ipairs(model:GetDescendants()) do
            if d:IsA("BasePart") then
                local n = string.lower(d.Name)
                if n:find("mold") or n:find("handle") or n:find("main") or n:find("glow") then best = d; break end
            end
        end
    end
    if not best then best = model:FindFirstChildWhichIsA("BasePart", true) end
    return best
end

function Fn.clickDebrisModel(model, label)
    if not model then return false, "none" end
    if not model.Parent then return false, "gone" end
    if model:IsA("ClickDetector") then
        local cd = model
        if type(fireclickdetector) ~= "function" then return false, "no fireclickdetector" end
        local ok = pcall(fireclickdetector, cd)
        if ok then return true, "clickdetector(self)" end
        return false, "clickdetector(self) failed"
    end
    local cd = model:FindFirstChildOfClass("ClickDetector")
    if not cd then
        local up = model.Parent
        if up and up.Name ~= "Debris" then cd = up:FindFirstChildWhichIsA("ClickDetector", true) end
    end
    if not cd then
        for _, d in ipairs(model:GetDescendants()) do
            if d:IsA("ClickDetector") then cd = d; break end
        end
    end
    if cd and type(fireclickdetector) == "function" then
        if not cd.Parent then return false, "cd gone" end
        local ok = pcall(fireclickdetector, cd)
        if ok then return true, "clickdetector" end
        return false, "clickdetector failed"
    end
    local prompt = model:FindFirstChildWhichIsA("ProximityPrompt", true)
    if prompt and type(fireproximityprompt) == "function" then
        local ok = pcall(fireproximityprompt, prompt)
        if ok then return true, "proximityprompt" end
    end
    local part = Fn.pickPart(model)
    if not part then return false, "no BasePart" end
    local ok, info = Fn.screenClickPart(part)
    return ok, (ok and ("VIM " .. info) or info)
end

function Fn.findHammerTarget(debris)
    if not debris then return nil, nil end
    for _, c in ipairs(debris:GetChildren()) do
        if c.Name ~= "Mold" then
            local glow = c:FindFirstChild("SwordGlow", true)
            if glow and glow:IsA("BasePart") then
                return c, glow
            end
        end
    end
    return nil, nil
end

function Fn.findMold()
    local debris = workspace:FindFirstChild("Debris")
    if not debris then return nil end
    local m = debris:FindFirstChild("Mold")
    if m then return m end
    for _, c in ipairs(debris:GetChildren()) do
        if string.lower(c.Name):find("mold", 1, true) then return c end
    end
    return nil
end

-- คลิก Mold แบบ remote (ไม่ใช้เมาส์จริง) ยิงหลายทางพร้อมกัน เพราะไม่รู้ว่าเกมฟัง ClickDetector ฝั่งไหน:
--   1) fireclickdetector     : ยิงเข้า engine (ฝั่ง server ได้รับ MouseClick)
--   2) firesignal MouseClick : ยิง signal ฝั่ง client (ถ้า LocalScript ของเกมฟัง MouseClick เอง)
--   3) getconnections ...:Fire: เรียก handler ที่ต่ออยู่กับ MouseClick ตรงๆ
-- คืน (ok, ข้อความบอกว่าแต่ละทางติดไหม) ไว้ลง log
local moldRemotesLogged = false
function Fn.moldClick(mold, n)
    if not (mold and mold.Parent) then return false, "gone" end
    local cd = mold:FindFirstChildOfClass("ClickDetector") or mold:FindFirstChildWhichIsA("ClickDetector", true)
    if not cd then return false, "no ClickDetector" end
    local anyOk = false
    local parts = {}
    if type(fireclickdetector) == "function" then
        local ok = pcall(fireclickdetector, cd)
        if not ok then ok = pcall(fireclickdetector, cd, 0) end -- บาง executor ต้องใส่ระยะ
        parts[#parts + 1] = "fcd=" .. tostring(ok)
        anyOk = anyOk or ok
    else
        parts[#parts + 1] = "fcd=missing"
    end
    if type(firesignal) == "function" then
        local ok = pcall(firesignal, cd.MouseClick, lp)
        parts[#parts + 1] = "sig=" .. tostring(ok)
        anyOk = anyOk or ok
    else
        parts[#parts + 1] = "sig=missing"
    end
    if type(getconnections) == "function" then
        local fired = 0
        pcall(function()
            for _, c in ipairs(getconnections(cd.MouseClick)) do
                if pcall(function() (c :: any):Fire(lp) end) then fired = fired + 1 end
            end
        end)
        parts[#parts + 1] = "conn=" .. tostring(fired)
        anyOk = anyOk or fired > 0
    else
        parts[#parts + 1] = "conn=missing"
    end
    -- ข้อมูลช่วยวิเคราะห์ตอนยังไม่ติด: ระยะจากตัวละครถึง Mold
    local r, mp = hrp(), mold.PrimaryPart or mold:FindFirstChild("Cube", true)
    if r and mp then parts[#parts + 1] = ("dist=%.0f"):format((r.Position - mp.Position).Magnitude) end
    -- ครั้งแรก: ลิสต์ remote ในเกมที่ชื่อมี mold/forge ลง log (แค่ลิสต์ ไม่ได้เรียก) ไว้ดูว่าเกมใช้ remote อะไร
    if not moldRemotesLogged then
        moldRemotesLogged = true
        pcall(function()
            local found = {}
            for _, d in ipairs(game:GetService("ReplicatedStorage"):GetDescendants()) do
                if (d:IsA("RemoteFunction") or d:IsA("RemoteEvent")) then
                    local nm = d.Name:lower()
                    local par = d.Parent and d.Parent.Parent and d.Parent.Parent.Name:lower() or ""
                    if nm:find("mold") or nm:find("forge") or par:find("forge") or par:find("mold") then
                        found[#found + 1] = d:GetFullName()
                    end
                end
            end
            log("mold/forge remotes: " .. (#found > 0 and table.concat(found, " | ") or "none"))
        end)
    end
    return anyOk, table.concat(parts, " ")
end

-- Auto Mold แยกทำงานเอง ไม่ขึ้นกับ busy ของ Auto Forge
-- คลิกทีละครั้งห่างกัน 0.35 วิ (ไม่สแปมทุก 0.04 วิ) สูงสุด 20 ครั้งต่อ Mold 1 อัน
local MOLD_CLICK_INTERVAL = 0.4
local MOLD_MAX_CLICKS = 20
local moldObj = nil
local moldClicks = 0
local moldDone = false
local moldLastClick = 0

task.spawn(function()
    if not Boot.waitReady() then return end
    while alive do
        task.wait(0.2)
        if not (alive and CFG.enabled and farmRunning() and CFG.doMold and playerAlive()) then
            moldObj, moldClicks, moldDone = nil, 0, false
        else
            local mold = Fn.findMold()
            if not mold then
                if moldObj then log("mold gone: " .. tostring(moldObj.Name) .. " after " .. tostring(moldClicks) .. " clicks") end
                moldObj, moldClicks, moldDone = nil, 0, false
            else
                if mold ~= moldObj then
                    moldObj, moldClicks, moldDone = mold, 0, false
                    local cd = mold:FindFirstChildOfClass("ClickDetector") or mold:FindFirstChildWhichIsA("ClickDetector", true)
                    log(("mold found: %s (%s) clickdetector=%s"):format(mold:GetFullName(), mold.ClassName, cd and "yes" or "no"))
                end
                if not moldDone and mold.Parent and (os.clock() - moldLastClick >= MOLD_CLICK_INTERVAL) then
                    moldLastClick = os.clock()
                    local ok, how = false, "error"
                    pcall(function() ok, how = Fn.moldClick(mold, moldClicks + 1) end)
                    moldClicks = moldClicks + 1
                    if moldClicks <= 3 then
                        log(("mold click #%d -> ok=%s how=%s"):format(moldClicks, tostring(ok), tostring(how)))
                    end
                    if moldClicks >= MOLD_MAX_CLICKS then
                        moldDone = true
                        log("mold stop: reached max clicks (" .. MOLD_MAX_CLICKS .. ") but mold still present")
                    end
                end
            end
        end
    end
end)

function Fn.debrisPulse()
    if Boot.loading or not alive then return end
    local now = os.clock()
    local debris = workspace:FindFirstChild("Debris")
    if not debris then return end
    if CFG.doHammer and (now - hammerClickAt >= 0.035) then
        hammerClickAt = now
        local model, glow = Fn.findHammerTarget(debris)
        if glow then
            local first = lastSword ~= glow
            if first then lastSword = glow end
            for _ = 1, 3 do
                if not glow.Parent then break end
                Fn.clickDebrisModel(glow, "SwordGlow")
            end
            if first then
                log(("hammer spam click: workspace.Debris.%s.SwordGlow"):format(tostring(model and model.Name or "?")))
            end
        else
            lastSword = nil
        end
    end
end

function Fn.craftOnce()
    local cycleStart = os.clock()
    log(("craft cycle start at %.3f"):format(cycleStart))
    local opened, openMode = Fn.openForge(active)
    if not opened then
        log("step 1 FAILED: could not open forge UI")
        setStatus("Forge: เปิดหน้า forge ไม่ได้")
        return false
    end
    pcall(Fn.installPerfectHooks)
    if openMode ~= "in_progress" then
    log("step 2: choose ores")
    local recipe = Fn.buildRecipe()
    if not recipe then
        log("step 2 FAILED: not enough ores in Stash/forge ore list (need >=3)")
        setStatus("Forge: ไม่มีแร่พอ (ต้องมีอย่างน้อย 3 ชิ้น)")
        return false
    end
    local typeOk = Fn.selectItemType(CFG.itemType)
    task.wait(0.15)
    if CFG.itemType == "Golem" and not typeOk then
        log("abort: cannot select Golem item type (locked?)")
        setStatus("Forge: Golem ยังถูกล็อก หรือเลือกแท็บ Golem ไม่ได้")
        return false
    end
    if not active() then
        log("aborted: feature off or character dead")
        return false
    end
    setStatus("Forge: เริ่ม forge (" .. CFG.itemType .. ")")
    local started, startVia = Fn.tryRemoteStart(recipe)
    if not started then
        log("remote start did not work -> switching to UI fallback")
        started, startVia = Fn.clickForgeByUi(recipe)
    end
    if not started then
        log("step 3 FAILED: could not start forge (remote + UI both failed)")
        setStatus("Forge: เริ่ม forge ไม่ได้")
        return false
    end
    log(("step 3 OK: forge started via %s | type=%s | ores=%s"):format(tostring(startVia), CFG.itemType, Fn.recipeText(recipe)))
    end
    log("step 4: waiting for minigames / EndScreen (auto perfect ON)")
    local t0 = os.clock()
    lastPhase = nil
    while os.clock() - t0 < 45 and active() do
        local mg = Fn.minigameVisible()
        local es = Fn.endScreen()
        local phase = mg or (es and "EndScreen") or "waiting"
        local changed = phase ~= lastPhase
        if changed then
            lastPhase = phase
            if phase ~= "waiting" then log("phase -> " .. phase) end
        end
        if es then
            if not CFG.doAccept then
                if changed then
                    log("step 5: EndScreen visible (Auto Accept OFF -> waiting manual Accept)")
                    setStatus("Forge: รอกด Accept เอง")
                end
                local t1 = os.clock()
                while os.clock() - t1 < 30 and active() and Fn.endScreen() do task.wait(0.15) end
                if not Fn.endScreen() then
                    crafted = crafted + 1
                    return true
                end
                return false
            end
            local nameObj = es:FindFirstChild("ItemName", true)
            local itemName = nameObj and tostring(nameObj.Text or "") or ""
            local accept = es:FindFirstChild("AcceptButton", true)
            if not accept then
                for _, d in ipairs(es:GetDescendants()) do
                    if d:IsA("GuiButton") then
                        local t = d:FindFirstChild("Title", true)
                        if t and tostring(t.Text or ""):lower():find("accept", 1, true) then accept = d; break end
                    end
                end
            end
            local qStat = es:FindFirstChild("Quality", true)
            if qStat then
                local texts = {}
                for _, d in ipairs(qStat:GetDescendants()) do
                    if d:IsA("TextLabel") and tostring(d.Text or "") ~= "" then
                        texts[#texts + 1] = tostring(d.Text)
                    end
                end
                local qTxt = qStat:FindFirstChild("Stat", true)
                log(("result craft quality: %s | all=%s | cycle=%.2fs"):format(
                    tostring(qTxt and qTxt.Text or "?"),
                    #texts > 0 and table.concat(texts, " / ") or "none",
                    os.clock() - cycleStart))
            else
                log(("result craft quality: Quality frame not found | cycle=%.2fs"):format(os.clock() - cycleStart))
            end
            if accept then
                local sig = guiSignalClick(accept)
                local okClick = sig or guiClick(accept)
                log(("step 5: EndScreen Accept clicked via %s | item=%s"):format(sig and "signal" or (okClick and "VIM" or "failed"), itemName ~= "" and itemName or "(unknown)"))
                crafted = crafted + 1
                setStatus(("Forge: สำเร็จ #%d %s"):format(crafted, itemName))
                local t1 = os.clock()
                while os.clock() - t1 < 3 and Fn.endScreen() do task.wait(0.1) end
                log(("forge cycle complete (#%d) total=%.2fs"):format(crafted, os.clock() - cycleStart))
                return true
            elseif changed then
                log("EndScreen visible but Accept button NOT found")
            end
        end
        task.wait(0.08)
    end
    log(("step 4 FAILED: timeout after 45s (last phase=%s)"):format(tostring(lastPhase)))
    setStatus("Forge: ไม่สำเร็จ (timeout)")
    return false
end

local function higherPriorityBusy()
    if not farmRunning() then return false end
    local ac = Addons.comet
    if ac and ac.hasComet then
        local ok, v = pcall(ac.hasComet)
        if ok and v then return true end
    end
    local as = Addons.santa
    if as and as.hasGift then
        local ok, v = pcall(as.hasGift)
        if ok and v then return true end
    end
    local ab = Addons.boss
    if ab then
        local ok, v = pcall(function()
            if ab.isBusy and ab.isBusy() then return true end
            if ab.isWarping and ab.isWarping() then return true end
            if ab.shouldRun and ab.shouldRun() then return true end
            return false
        end)
        if ok and v then return true end
    end
    local ap = Addons.potion
    if ap and ap.isBusy and ap.isBusy() then return true end
    if Addons.dungeonBusy and Addons.dungeonBusy() then return true end
    if Addons.raidBusy and Addons.raidBusy() then return true end
    return false
end

if forgeRenderConn then
    pcall(function() forgeRenderConn:Disconnect() end)
    forgeRenderConn = nil
end
forgeRenderConn = RunService.RenderStepped:Connect(function()
    if not alive then return end
    -- เรียก endScreen ครั้งเดียวต่อเฟรม (เดิมเรียกซ้ำ 2 ครั้ง)
    local es = Fn.endScreen()
    if CFG.doHammer and CFG.enabled and farmRunning() and not es then
        pcall(Fn.debrisPulse)
    end
    if not (busy or CFG.perfect) then return end
    if es then return end
    if CFG.perfect then
        pcall(Fn.hammerPulse)
    end
end)

task.spawn(function()
    if not Boot.waitReady() then return end
    local nextTryAt = 0
    while alive do
        local now = os.clock()
        if CFG.perfect and now >= nextHookAt then
            nextHookAt = now + 2
            pcall(Fn.installPerfectHooks)
        end
        if not (alive and CFG.enabled and farmRunning()) then
            busy = false
            nextTryAt = 0
            task.wait(0.25)
        elseif sellRunning or sellBusy or (Addons.dungeonBusy and Addons.dungeonBusy()) or (Addons.raidBusy and Addons.raidBusy()) then
            busy = false
            nextTryAt = now + 1
            task.wait(0.25)
        elseif Addons.ms and Addons.ms.getMode and Addons.ms.getMode() == "mob" then
            -- โหมดตีมอน: ไม่แย่งเวลาไป forge
            busy = false
            nextTryAt = now + 1
            task.wait(0.25)
        else
            if now >= nextTryAt then
                if sellRunning or sellBusy or higherPriorityBusy() then
                    nextTryAt = now + 1
                else
                    local recipe = Fn.buildRecipe()
                    if not recipe then
                        Fn.logOnce("waiting for ores: not enough ore in Stash/forge list (need >=3)")
                        setStatus("Forge: รอแร่ใน Stash (ต้องมี ≥3 ชิ้น)")
                        nextTryAt = now + 2
                    else
                        Fn.logOnce("auto forge running")
                        busy = true
                        local ok, res = pcall(Fn.craftOnce)
                        busy = false
                        if not ok then
                            failed = failed + 1
                            log("error: " .. tostring(res))
                            setStatus("Forge error: " .. tostring(res))
                            nextTryAt = os.clock() + 2
                        elseif res then
                            nextTryAt = os.clock() + 0.4
                        else
                            failed = failed + 1
                            nextTryAt = os.clock() + 12 -- ล้มเหลว พัก 12 วิ กันหยุด farm ถี่
                        end
                    end
                end
            else
                task.wait(0.2)
            end
        end
    end
end)

Addons.forge = {
    stop = function()
        log("addon stopped")
        alive = false
        busy = false
        pcall(Fn.restorePerfectHooks)
        if forgeRenderConn then
            pcall(function() forgeRenderConn:Disconnect() end)
            forgeRenderConn = nil
        end
    end,
    getEnabled = function()
        return CFG.enabled
    end,
    setEnabled = function(v)
        CFG.enabled = v and true or false
        log("toggle: " .. (CFG.enabled and "ON" or "OFF"))
        if not CFG.enabled then setStatus("Forge: ปิด / off") end
        saveConfig()
        syncUI()
    end,
    getItemType = function()
        return CFG.itemType
    end,
    setItemType = function(v)
        CFG.itemType = (v == "Armor" or v == "Golem") and v or "Weapon"
        log("item type set to " .. CFG.itemType)
        saveConfig()
        syncUI()
    end,
    getOresPerForge = function()
        return CFG.oresPerForge
    end,
    setOresPerForge = function(v)
        CFG.oresPerForge = math.clamp(math.floor(tonumber(v) or CFG.oresPerForge), 3, 10)
        log("ores per forge set to " .. tostring(CFG.oresPerForge))
        saveConfig()
        syncUI()
    end,
    getPerfect = function()
        return CFG.perfect
    end,
    setPerfect = function(v)
        CFG.perfect = v and true or false
        log("perfect mode: " .. (CFG.perfect and "ON" or "OFF"))
        if CFG.perfect then
            nextHookAt = 0
            pcall(Fn.installPerfectHooks)
        end
        saveConfig()
        syncUI()
    end,
    getMelt = function() return CFG.doMelt end,
    setMelt = function(v) CFG.doMelt = v and true or false; saveConfig(); syncUI() end,
    getPour = function() return CFG.doPour end,
    setPour = function(v) CFG.doPour = v and true or false; saveConfig(); syncUI() end,
    getMold = function() return CFG.doMold end,
    setMold = function(v) CFG.doMold = v and true or false; saveConfig(); syncUI() end,
    getHammer = function() return CFG.doHammer end,
    setHammer = function(v) CFG.doHammer = v and true or false; saveConfig(); syncUI() end,
    getAccept = function() return CFG.doAccept end,
    setAccept = function(v) CFG.doAccept = v and true or false; log("auto accept: " .. (CFG.doAccept and "ON" or "OFF")); saveConfig(); syncUI() end,
    getSelectedOres = function()
        local out = {}
        if type(CFG.selectedOres) == "table" then
            for k, v in pairs(CFG.selectedOres) do
                local name = (type(k) == "number") and v or (v and k or nil)
                if type(name) == "string" and name ~= "" then out[#out + 1] = name end
            end
        end
        table.sort(out)
        return out
    end,
    setSelectedOres = function(listOrSet)
        local arr, seen = {}, {}
        if type(listOrSet) == "table" then
            for k, v in pairs(listOrSet) do
                local name = (type(k) == "number") and v or (v and k or nil)
                if type(name) == "string" and name ~= "" then
                    local c = Fn.cleanOreName(name)
                    local key = Fn.oreNameKey(c)
                    if key ~= "" and not seen[key] then
                        seen[key] = true
                        arr[#arr + 1] = c
                    end
                end
            end
        end
        table.sort(arr)
        CFG.selectedOres = arr
        log("selected forge ores: " .. (#arr > 0 and table.concat(arr, ", ") or "ALL"))
        saveConfig()
    end,
    isBusy = function()
        return busy
    end,
    getStatus = function()
        return statusText
    end,
}
task.defer(syncUI)

end)()

-- ============================================================
Boot.advance(92)
-- 6) AUTO CLAIM REWARDS (Codex / Mail / LevelRewards / MedalQuest / QuestBoard)
-- ============================================================

;(function()
local CFG = {
    codex = false,
    mail = false,
    level = false,
    medal = false,
    questBoard = false,
    daily = false,
    altar = false,
    group = false,
    seasonal = false,
    seasonalMinReady = 1,
    seasonalPollSec = 2,
    returning = false,
    intervalSec = 30,
    mailDelaySec = 0.2,
    debug = false,
}

Addons.cfg.claim = CFG

local function saveConfig()
    if Addons.save then Addons.save() end
end

local function loadConfig()
    local data = Addons.readSection("claim")
    if not data then return end
    for k, v in pairs(data) do
        if CFG[k] ~= nil and type(v) == type(CFG[k]) then
            CFG[k] = v
        end
    end
end

loadConfig()
CFG.intervalSec = math.clamp(math.floor(tonumber(CFG.intervalSec) or 30), 5, 600)
CFG.mailDelaySec = math.clamp(CFG.mailDelaySec, 0.1, 5)
CFG.seasonalMinReady = math.clamp(math.floor(tonumber(CFG.seasonalMinReady) or 1), 1, 3)
CFG.seasonalPollSec = math.clamp(math.floor(tonumber(CFG.seasonalPollSec) or 2), 1, 60)

local alive = true

local function log(s)
    print("[AutoClaim] " .. tostring(s))
end

local function syncUI()
    local ms = Addons.ms
    if ms and ms.refreshUI then pcall(ms.refreshUI) end
end

-- เรียก RemoteFunction พร้อมเวลาหมด กันลูปค้างถ้าเซิร์ฟเวอร์ไม่ตอบ
local function invoke(service, name, ...)
    local rf = Fn.getRemote(service, name)
    if not rf then return false, "remote not found" end
    local ok, res = invokeWithTimeout(rf, 8, ...)
    if ok then return true, res end
    return false, res
end

-- แปลงผลที่เซิร์ฟเวอร์คืนจาก remote claim: list ของ { Ok = bool, Message = string }
-- (trace จริง: MailService.RF.Claim(guid) -> {{Message="Claimed!", Ok=true}})
-- คืน claimed (จำนวน Ok == true), failed, ข้อความล่าสุด — nil ถ้าไม่ใช่รูปแบบนี้
function Fn.claimReply(res)
    if type(res) ~= "table" then return nil end
    local entries = res
    if type(res.Ok) == "boolean" then entries = { res } end
    local okN, failN, msg = 0, 0, nil
    for _, e in ipairs(entries) do
        if type(e) == "table" then
            if e.Ok == true then okN = okN + 1 else failN = failN + 1 end
            if type(e.Message) == "string" and e.Message ~= "" then msg = e.Message end
        end
    end
    if okN == 0 and failN == 0 then return nil end
    return okN, failN, msg
end

-- เรียก remote claim 1 ครั้ง + ตีความผล -> (success, ข้อความ log)
-- success = remote ไม่ error และ (ถ้าเซิร์ฟเวอร์คืน {Ok, Message}) มีรายการ Ok == true อย่างน้อย 1
function Fn.claimCall(service, name, ...)
    local ok, res = invoke(service, name, ...)
    if not ok then return false, ("%s.%s error: %s"):format(service, name, tostring(res)) end
    local okN, failN, msg = Fn.claimReply(res)
    if okN then
        return okN > 0, ("%s.%s claimed=%d failed=%d msg=%s"):format(service, name, okN, failN, tostring(msg))
    end
    return true, ("%s.%s res=%s"):format(service, name, tostring(res))
end

local clickUi = Addons.gameUi.guiSignalClick

-- อ่านรายการที่รับได้จากผลของ MedalQuestService.RF.Check
function Fn.medalEntries(res)
    local out, seen = {}, {}
    local function add(v)
        if type(v) == "string" or type(v) == "number" then
            local key = tostring(v)
            if key ~= "" and not seen[key] then
                seen[key] = true
                out[#out + 1] = v
            end
        elseif type(v) == "table" then
            local id = v.id or v.medalId or v.Id or v.MedalId or v.name or v.Name
            if id ~= nil then add(id) end
        end
    end
    if type(res) == "table" then
        for k, v in pairs(res) do
            if type(k) == "number" then add(v)
            elseif type(k) == "string" and v == true then add(k)
            elseif type(k) == "string" and type(v) == "table" then add(v)
            end
        end
    end
    return out
end

function Fn.runCodex()
    local ok, msg = Fn.claimCall("CodexService", "ClaimAll")
    return ok, ("Codex " .. msg)
end

function Fn.runMail()
    if not alive or not CFG.mail then return false, "Mail: stopped" end
    local ok, res = invoke("MailService", "GetMailbox")
    if not ok then return false, ("Mail GetMailbox error: %s"):format(tostring(res)) end
    local mailbox = type(res) == "table" and (type(res.Mails) == "table" and res or res[1])
    if type(mailbox) ~= "table" or type(mailbox.Mails) ~= "table" then
        return false, "Mail GetMailbox returned invalid data"
    end
    local claimed, attempted, last = 0, 0, nil
    for _, mail in ipairs(mailbox.Mails) do
        if not alive or not CFG.mail then break end
        if type(mail) == "table" and type(mail.Id) == "string" and mail.Id ~= ""
            and mail.Claimable == true and mail.Claimed ~= true and mail.Expired ~= true then
            attempted = attempted + 1
            local okClaim, reply = invoke("MailService", "Claim", mail.Id)
            local okN, _, msg = Fn.claimReply(reply)
            if okClaim and okN and okN > 0 then claimed = claimed + 1 end
            last = msg or tostring(reply)
            task.wait(CFG.mailDelaySec)
        end
    end
    return attempted == 0 or claimed > 0, ("Mail claimed %d/%d last=%s"):format(claimed, attempted, tostring(last))
end

function Fn.runLevel()
    local ok, msg = Fn.claimCall("LevelRewardsService", "ClaimAll")
    return ok, ("LevelRewards " .. msg)
end

function Fn.runMedal()
    local okCheck, resCheck = invoke("MedalQuestService", "Check")
    if not okCheck then
        return false, ("MedalQuest Check failed res=%s"):format(tostring(resCheck))
    end
    local entries = Fn.medalEntries(resCheck)
    if #entries > 0 then
        local claimed, last = 0, nil
        for _, entry in ipairs(entries) do
            if not alive then break end
            local okClaim, msg = Fn.claimCall("MedalQuestService", "Claim", entry)
            if okClaim then claimed = claimed + 1 end
            last = msg
            task.wait(0.2)
        end
        return claimed > 0, ("MedalQuest Claim %d/%d last=%s"):format(claimed, #entries, tostring(last))
    end
    local okClaim, msg = Fn.claimCall("MedalQuestService", "Claim")
    return okClaim, ("MedalQuest Claim(no arg) " .. msg)
end

function Fn.runQuestBoard()
    local okQuest, msgQuest = Fn.claimCall("QuestBoardService", "ClaimQuest")
    task.wait(0.2)
    local okChest, msgChest = Fn.claimCall("QuestBoardService", "ClaimChest")
    return (okQuest or okChest), ("QuestBoard ClaimQuest=%s ClaimChest=%s"):format(tostring(msgQuest), tostring(msgChest))
end

function Fn.runDaily()
    local ok, msg = Fn.claimCall("DailyLoginService", "Claim")
    return ok, ("DailyLogin " .. msg)
end

function Fn.runAltar()
    local okOffer, msgOffer = Fn.claimCall("TwilightAltarService", "Offer")
    task.wait(0.2)
    local okClaim, msgClaim = Fn.claimCall("TwilightAltarService", "ClaimDaily")
    return (okOffer or okClaim), ("TwilightAltar Offer=%s ClaimDaily=%s"):format(tostring(msgOffer), tostring(msgClaim))
end

function Fn.runGroup()
    local okCheck, msgCheck = Fn.claimCall("GroupRewardService", "Check")
    task.wait(0.2)
    local okClaim, msgClaim = Fn.claimCall("GroupRewardService", "Claim")
    return (okCheck or okClaim), ("GroupReward Check=%s Claim=%s"):format(tostring(msgCheck), tostring(msgClaim))
end

-- ปุ่มรับรางวัลอีเวนต์: PlayerGui.EventPageV2.Window.Frame.Content.Frostforge.Pages.Hearth.Open1..3
function Fn.eventOpenButtons()
    local pg = lp:FindFirstChildOfClass("PlayerGui")
    local cur = pg
    for _, n in ipairs({ "EventPageV2", "Window", "Frame", "Content", "Frostforge", "Pages", "Hearth" }) do
        cur = cur and cur:FindFirstChild(n)
    end
    if not cur then return nil end
    local out = {}
    for i = 1, 3 do
        local b = cur:FindFirstChild("Open" .. i)
        if b and b:IsA("GuiButton") then out[#out + 1] = b end
    end
    return out
end

function Fn.runSeasonal()
    if not alive or not CFG.seasonal then return false, "Seasonal Hearth: stopped" end
    local btns = Fn.eventOpenButtons()
    if not btns then
        return false, "EventPageV2.Window.Frame.Content.Frostforge.Pages.Hearth not found (open event page first?)"
    end
    local need = CFG.seasonalMinReady
    local ready = 0
    for _, b in ipairs(btns) do
        if b.Visible and b.Active and b.Interactable then ready = ready + 1 end
    end
    if ready < need then return false, ("Seasonal Hearth waiting ready %d/%d"):format(ready, need) end
    local clicked = 0
    for _, b in ipairs(btns) do
        if not alive or not CFG.seasonal then break end
        if b.Visible and b.Active and b.Interactable then
            if clickUi(b) then clicked = clicked + 1 end
            task.wait(0.25)
        end
    end
    return clicked > 0, ("Seasonal Hearth clicked Open %d/%d"):format(clicked, #btns)
end

function Fn.runReturning()
    local okQ, msgQ = Fn.claimCall("ReturningEventService", "ClaimQuest")
    task.wait(0.2)
    local okT, msgT = Fn.claimCall("ReturningEventService", "ClaimTier")
    return (okQ or okT), ("ReturningEvent ClaimQuest=%s ClaimTier=%s"):format(tostring(msgQ), tostring(msgT))
end

local TASKS = {
    { key = "codex", label = "Codex", enabled = function() return CFG.codex end, run = Fn.runCodex },
    { key = "mail", label = "Mail", enabled = function() return CFG.mail end, run = Fn.runMail },
    { key = "level", label = "LevelRewards", enabled = function() return CFG.level end, run = Fn.runLevel },
    { key = "medal", label = "MedalQuest", enabled = function() return CFG.medal end, run = Fn.runMedal },
    { key = "questBoard", label = "QuestBoard", enabled = function() return CFG.questBoard end, run = Fn.runQuestBoard },
    { key = "daily", label = "DailyLogin", enabled = function() return CFG.daily end, run = Fn.runDaily },
    { key = "altar", label = "TwilightAltar", enabled = function() return CFG.altar end, run = Fn.runAltar },
    { key = "group", label = "GroupReward", enabled = function() return CFG.group end, run = Fn.runGroup },
    { key = "seasonal", label = "SeasonalEvent", enabled = function() return CFG.seasonal end, run = Fn.runSeasonal, interval = function() return CFG.seasonalPollSec end },
    { key = "returning", label = "ReturningEvent", enabled = function() return CFG.returning end, run = Fn.runReturning },
}

task.spawn(function()
    if not Boot.waitReady() then return end
    local nextAt, wasOn = {}, {}
    while alive do
        local now = os.clock()
        for _, taskDef in ipairs(TASKS) do
            if not alive then break end
            if not taskDef.enabled() then
                wasOn[taskDef.key] = false
                nextAt[taskDef.key] = nil
            else
                if not wasOn[taskDef.key] then
                    wasOn[taskDef.key] = true
                    nextAt[taskDef.key] = now -- ทำงานทันทีเมื่อเพิ่งเปิด toggle
                end
                if now >= (nextAt[taskDef.key] or 0) then
                    local pollSec = (taskDef.interval and taskDef.interval()) or CFG.intervalSec
                    nextAt[taskDef.key] = now + pollSec
                    local ok, success, msg = pcall(taskDef.run)
                    if CFG.debug then
                        if ok then
                            log(("%s -> %s"):format(taskDef.label, tostring(msg)))
                        else
                            log(("%s error: %s"):format(taskDef.label, tostring(success)))
                        end
                    end
                end
            end
        end
        task.wait(0.5)
    end
end)

Addons.claim = {
    stop = function()
        alive = false
    end,
    getCodex = function() return CFG.codex end,
    setCodex = function(v) CFG.codex = v and true or false; saveConfig(); syncUI() end,
    getMail = function() return CFG.mail end,
    setMail = function(v) CFG.mail = v and true or false; saveConfig(); syncUI() end,
    getLevel = function() return CFG.level end,
    setLevel = function(v) CFG.level = v and true or false; saveConfig(); syncUI() end,
    getMedal = function() return CFG.medal end,
    setMedal = function(v) CFG.medal = v and true or false; saveConfig(); syncUI() end,
    getQuestBoard = function() return CFG.questBoard end,
    setQuestBoard = function(v) CFG.questBoard = v and true or false; saveConfig(); syncUI() end,
    getDaily = function() return CFG.daily end,
    setDaily = function(v) CFG.daily = v and true or false; saveConfig(); syncUI() end,
    getAltar = function() return CFG.altar end,
    setAltar = function(v) CFG.altar = v and true or false; saveConfig(); syncUI() end,
    getGroup = function() return CFG.group end,
    setGroup = function(v) CFG.group = v and true or false; saveConfig(); syncUI() end,
    getSeasonal = function() return CFG.seasonal end,
    setSeasonal = function(v) CFG.seasonal = v and true or false; saveConfig(); syncUI() end,
    getSeasonalMinReady = function() return CFG.seasonalMinReady end,
    setSeasonalMinReady = function(v)
        CFG.seasonalMinReady = math.clamp(math.floor(tonumber(v) or CFG.seasonalMinReady), 1, 3)
        saveConfig()
        syncUI()
    end,
    getSeasonalPoll = function() return CFG.seasonalPollSec end,
    setSeasonalPoll = function(v)
        CFG.seasonalPollSec = math.clamp(math.floor(tonumber(v) or CFG.seasonalPollSec), 1, 60)
        saveConfig()
        syncUI()
    end,
    getReturning = function() return CFG.returning end,
    setReturning = function(v) CFG.returning = v and true or false; saveConfig(); syncUI() end,
    getInterval = function() return CFG.intervalSec end,
    setInterval = function(v)
        CFG.intervalSec = math.clamp(math.floor(tonumber(v) or CFG.intervalSec), 5, 600)
        saveConfig()
        syncUI()
    end,
    getStatus = function()
        local parts = {}
        if CFG.codex then parts[#parts + 1] = "Codex" end
        if CFG.mail then parts[#parts + 1] = "Mail" end
        if CFG.level then parts[#parts + 1] = "LevelRewards" end
        if CFG.medal then parts[#parts + 1] = "MedalQuest" end
        if CFG.questBoard then parts[#parts + 1] = "QuestBoard" end
        if CFG.daily then parts[#parts + 1] = "DailyLogin" end
        if CFG.altar then parts[#parts + 1] = "TwilightAltar" end
        if CFG.group then parts[#parts + 1] = "GroupReward" end
        if CFG.seasonal then parts[#parts + 1] = "SeasonalEvent" end
        if CFG.returning then parts[#parts + 1] = "ReturningEvent" end
        return "AutoClaim: " .. (#parts > 0 and table.concat(parts, ", ") or "off")
    end,
}
task.defer(syncUI)

end)()

-- ============================================================
Boot.advance(94)
-- 7) AUTO DUNGEON (DungeonService / MatchmakingService / UI / ProximityPrompt)
-- ============================================================

;(function()
local CFG = {
    enabled = false,
    index = 1,
    tier = 1,
    delaySec = 10,
    staySec = 45,
    debug = true,
}

Addons.cfg.dungeon = CFG

local function saveConfig()
    if Addons.save then Addons.save() end
end

local function loadConfig()
    local data = Addons.readSection("dungeon")
    if not data then return end
    for k, v in pairs(data) do
        -- ข้าม enabled: เปิดสวิตช์ที่เซฟไว้ไม่ควรทำให้รันเองตอนโหลด
        if k ~= "enabled" and CFG[k] ~= nil and type(v) == type(CFG[k]) then
            CFG[k] = v
        end
    end
end

loadConfig()
CFG.index = math.clamp(math.floor(tonumber(CFG.index) or 1), 1, 2)
CFG.tier = math.clamp(math.floor(tonumber(CFG.tier) or 1), 1, 10)
CFG.delaySec = math.clamp(math.floor(tonumber(CFG.delaySec) or 10), 3, 120)
CFG.staySec = math.clamp(math.floor(tonumber(CFG.staySec) or 45), 5, 600)

local alive = true
local busy = false

local function log(s)
    print("[AutoDungeon] " .. tostring(s))
end

local function dlog(s)
    if CFG.debug then log(s) end
end

local function syncUI()
    local ms = Addons.ms
    if ms and ms.refreshUI then pcall(ms.refreshUI) end
end

local function fmt(v)
    if type(v) == "table" then
        local parts = {}
        for k, x in pairs(v) do
            if #parts >= 8 then parts[#parts + 1] = "..." break end
            parts[#parts + 1] = tostring(k) .. "=" .. tostring(x)
        end
        return "{" .. table.concat(parts, ",") .. "}"
    end
    return tostring(v)
end

local function invoke(service, name, ...)
    local rf = Fn.getRemote(service, name)
    if not rf then return false, "remote not found" end
    local ok, res = invokeWithTimeout(rf, 8, ...)
    return ok, res
end

-- หา ProximityPrompt ของ DungeonReturn / DungeonSealed ใน Workspace
function Fn.promptKind(d)
    local anc = d.Parent
    local depth = 0
    while anc and depth < 5 do
        if anc.Name == "DungeonReturn" then return "DungeonReturn" end
        if anc.Name == "DungeonSealed" then return "DungeonSealed" end
        anc = anc.Parent
        depth = depth + 1
    end
    local ok, full = pcall(function() return d:GetFullName() end)
    if ok and type(full) == "string" then
        local low = full:lower()
        if low:find("dungeonreturn", 1, true) then return "DungeonReturn" end
        if low:find("dungeonsealed", 1, true) then return "DungeonSealed" end
    end
    return nil
end

function Fn.promptPath(d)
    local ok, full = pcall(function() return d:GetFullName() end)
    return ok and tostring(full) or "?"
end

function Fn.scanPrompts()
    local found = { DungeonReturn = nil, DungeonSealed = nil, total = 0 }
    local ok, list = pcall(function() return workspace:GetDescendants() end)
    if ok and type(list) == "table" then
        for _, d in ipairs(list) do
            if d:IsA("ProximityPrompt") then
                found.total = found.total + 1
                local kind = Fn.promptKind(d)
                if kind and not found[kind] then found[kind] = d end
            end
        end
    end
    return found
end

local function firePrompt(p, label)
    if not p then return false, "no prompt" end
    local method = "fireproximityprompt"
    local ok, err
    if type(fireproximityprompt) == "function" then
        ok, err = pcall(fireproximityprompt, p)
    else
        method = "InputHoldBegin/End"
        ok, err = pcall(function()
            local old = p.HoldDuration
            p.HoldDuration = 0
            local okHold, errHold = pcall(function()
                p:InputHoldBegin()
                task.wait(0.05)
                p:InputHoldEnd()
            end)
            -- คืนค่าเดิมเสมอ แม้ InputHold จะ error กลางทาง
            pcall(function() p.HoldDuration = old end)
            if not okHold then error(errHold) end
        end)
    end
    log(("prompt %s enabled=%s method=%s ok=%s err=%s path=%s"):format(
        tostring(label), tostring(p.Enabled), method, tostring(ok), tostring(err), Fn.promptPath(p)))
    return ok, err
end

function Fn.findDeep(root, name)
    if not root then return nil end
    local ok, d = pcall(function() return root:FindFirstChild(name, true) end)
    return ok and d or nil
end

function Fn.scanUI()
    local pg = lp:FindFirstChild("PlayerGui")
    local view = Fn.findDeep(pg, "DungeonView")
    local cardName = "Dungeon_" .. tostring(CFG.index)
    local card = (view and Fn.findDeep(view, cardName)) or (pg and Fn.findDeep(pg, cardName)) or nil
    -- ใช้ปุ่ม Hit ใน card ของ index นี้เท่านั้น (ไม่ fallback ไปปุ่ม Hit ทั่วไปใน view ซึ่งอาจเป็นดันเจี้ยนอื่น)
    local hit = card and Fn.findDeep(card, "Hit") or nil
    return { pg = pg, view = view, card = card, hit = hit }
end

function Fn.clickButton(btn, label)
    if not btn then
        log(("click %s skipped: button not found"):format(tostring(label)))
        return false, "no button"
    end
    local ok = Addons.gameUi.guiClick(btn, true)
    local err = not ok and "click not sent" or nil
    log(("click %s class=%s visible=%s ok=%s err=%s"):format(
        tostring(label), tostring(btn.ClassName), tostring(btn.Visible), tostring(ok), tostring(err)))
    return ok, err
end

function Fn.diagLine(prompts, ui)
    local rem = {}
    local pairsToCheck = {
        { "DungeonService", "Enter" },
        { "DungeonService", "ChooseTier" },
        { "MatchmakingService", "Search" },
        { "MatchmakingService", "Respond" },
        { "MatchmakingService", "GetState" },
    }
    for _, def in ipairs(pairsToCheck) do
        local r = Fn.getRemote(def[1], def[2])
        rem[#rem + 1] = def[2] .. "=" .. (r and "yes" or "no")
    end
    local proxDefs = RS:FindFirstChild("Proximities")
    local defReturn = proxDefs and proxDefs:FindFirstChild("DungeonReturn") ~= nil
    local defSealed = proxDefs and proxDefs:FindFirstChild("DungeonSealed") ~= nil
    log(("diag remotes[%s] UI[DungeonView=%s card%s=%s hit=%s] proxDefs[return=%s sealed=%s] prompts[total=%s return=%s sealed=%s]"):format(
        table.concat(rem, ","),
        tostring(ui.view ~= nil), tostring(CFG.index), tostring(ui.card ~= nil), tostring(ui.hit ~= nil),
        tostring(defReturn), tostring(defSealed),
        tostring(prompts.total),
        tostring(prompts.DungeonReturn ~= nil), tostring(prompts.DungeonSealed ~= nil)))
end

local function attemptEnter(prompts)
    if not (alive and CFG.enabled) then return false end
    local ui = Fn.scanUI()
    Fn.diagLine(prompts, ui)

    if prompts.DungeonSealed then
        firePrompt(prompts.DungeonSealed, "DungeonSealed(outside)")
        task.wait(0.2)
    end
    if not (alive and CFG.enabled) then return false end

    local cardName = "Dungeon_" .. tostring(CFG.index)
    if ui.hit then
        Fn.clickButton(ui.hit, cardName .. ".Hit")
    elseif ui.card then
        Fn.clickButton(ui.card, cardName)
    else
        log(("UI: %s not found in PlayerGui; continue with remotes"):format(cardName))
    end
    task.wait(0.3)
    if not (alive and CFG.enabled) then return false end

    local okTier, resTier = invoke("DungeonService", "ChooseTier", CFG.tier)
    log(("ChooseTier(%s) ok=%s res=%s"):format(tostring(CFG.tier), tostring(okTier), fmt(resTier)))
    task.wait(0.3)
    if not (alive and CFG.enabled) then return false end

    local okState, resState = invoke("MatchmakingService", "GetState")
    log(("Matchmaking GetState ok=%s res=%s"):format(tostring(okState), fmt(resState)))

    -- TODO(Garnt): ชื่อห้อง Search ฮาร์ดโค้ด "Frostbound Workshop" — dungeon index อื่นต้องใช้ชื่อห้องของดันนั้น (ยังไม่ยืนยัน)
    local okSearch, resSearch = invoke("MatchmakingService", "Search", "Frostbound Workshop", CFG.tier, 1, 0)
    log(("Matchmaking Search ok=%s res=%s"):format(tostring(okSearch), fmt(resSearch)))
    task.wait(0.3)
    if not (alive and CFG.enabled) then return false end

    local okRespond, resRespond = invoke("MatchmakingService", "Respond", true)
    log(("Matchmaking Respond(true) ok=%s res=%s"):format(tostring(okRespond), fmt(resRespond)))
    task.wait(0.3)
    if not (alive and CFG.enabled) then return false end

    local okEnter, resEnter = invoke("DungeonService", "Enter", CFG.index)
    log(("Dungeon Enter(%s) ok=%s res=%s"):format(tostring(CFG.index), tostring(okEnter), fmt(resEnter)))
    task.wait(1.5)

    -- verify เข้าดันสำเร็จ: ต้องเจอ DungeonReturn เท่านั้น (DungeonSealed = prompt ทางเข้าด้านนอก ไม่ใช่หลักฐานว่าอยู่ในดัน)
    local after = Fn.scanPrompts()
    if after.DungeonReturn then
        log("enter verify: inside dungeon (DungeonReturn prompt found)")
        return true
    end
    log(("enter verify: still outside (DungeonReturn not found, sealed=%s)"):format(tostring(after.DungeonSealed ~= nil)))
    return false
end

-- true เมื่อ addon อื่นกำลังใช้ตัวละคร/หน้าจออยู่ (dungeon ต้องรอ ไม่แย่ง)
local function otherAddonBusy()
    if sellRunning or sellBusy then return true end
    local ac = Addons.comet
    if ac and ac.hasComet then
        local ok, v = pcall(ac.hasComet)
        if ok and v then return true end
    end
    local as = Addons.santa
    if as and as.hasGift then
        local ok, v = pcall(as.hasGift)
        if ok and v then return true end
    end
    local ab = Addons.boss
    if ab then
        local ok, v = pcall(function()
            if ab.isBusy and ab.isBusy() then return true end
            if ab.isWarping and ab.isWarping() then return true end
            if ab.shouldRun and ab.shouldRun() then return true end
            return false
        end)
        if ok and v then return true end
    end
    local af = Addons.forge
    if af and af.isBusy and af.isBusy() then return true end
    local ap = Addons.potion
    if ap and ap.isBusy and ap.isBusy() then return true end
    local ar = Addons.raid
    if ar and ar.isBusy then
        local ok, v = pcall(ar.isBusy)
        if ok and v then return true end
    end
    return false
end

task.spawn(function()
    if not Boot.waitReady() then return end
    local wasOn = false
    local nextAt = 0
    local nextExitAt = 0
    local insideAt = nil
    while alive do
        if not CFG.enabled then
            if wasOn then log("disabled") end
            wasOn = false
            insideAt = nil
            nextExitAt = 0
            busy = false
        else
            local now = os.clock()
            if not wasOn then
                wasOn = true
                nextAt = 0
                nextExitAt = 0
                insideAt = nil
                log(("enabled index=%s tier=%s delay=%ss stay=%ss"):format(
                    tostring(CFG.index), tostring(CFG.tier), tostring(CFG.delaySec), tostring(CFG.staySec)))
            end

            local prompts = Fn.scanPrompts()
            local inDungeon = prompts.DungeonReturn ~= nil
            if inDungeon then
                busy = true
                if not insideAt then
                    insideAt = now
                    nextExitAt = 0
                    log(("in dungeon detected prompt=%s; wait %ss then press DungeonReturn"):format(
                        Fn.promptPath(prompts.DungeonReturn), tostring(CFG.staySec)))
                end
                -- แยก nextExitAt จาก nextAt: ถ้า firePrompt ล้มเหลวให้ลองใหม่ทุก 1 วิ โดยไม่รีเซ็ต insideAt
                if now >= nextExitAt and now - insideAt >= CFG.staySec then
                    local okF, errF = firePrompt(prompts.DungeonReturn, "DungeonReturn")
                    if okF then
                        insideAt = nil
                        nextExitAt = 0
                        nextAt = now + CFG.delaySec
                    else
                        log("DungeonReturn failed: " .. tostring(errF) .. " -> retry in 1s")
                        nextExitAt = now + 1
                    end
                end
            else
                insideAt = nil
                nextExitAt = 0
                busy = false
                if now >= nextAt then
                    if otherAddonBusy() then
                        nextAt = now + 1 -- addon อื่นกำลังทำงาน รอคิว
                    else
                        nextAt = now + CFG.delaySec
                        busy = true
                        local ok, err = pcall(attemptEnter, prompts)
                        busy = false
                        if not ok then log("attempt error: " .. tostring(err)) end
                    end
                end
            end
        end
        task.wait(0.5)
    end
end)

Addons.dungeon = {
    stop = function()
        alive = false
    end,
    isActive = function()
        return alive and CFG.enabled == true
    end,
    isBusy = function()
        return alive and CFG.enabled == true and busy
    end,
    getEnabled = function() return CFG.enabled end,
    setEnabled = function(v)
        CFG.enabled = v and true or false
        saveConfig()
        syncUI()
    end,
    getIndex = function() return CFG.index end,
    setIndex = function(v)
        CFG.index = math.clamp(math.floor(tonumber(v) or CFG.index), 1, 2)
        saveConfig()
        syncUI()
    end,
    getTier = function() return CFG.tier end,
    setTier = function(v)
        CFG.tier = math.clamp(math.floor(tonumber(v) or CFG.tier), 1, 10)
        saveConfig()
        syncUI()
    end,
    getDelay = function() return CFG.delaySec end,
    setDelay = function(v)
        CFG.delaySec = math.clamp(math.floor(tonumber(v) or CFG.delaySec), 3, 120)
        saveConfig()
        syncUI()
    end,
    getStay = function() return CFG.staySec end,
    setStay = function(v)
        CFG.staySec = math.clamp(math.floor(tonumber(v) or CFG.staySec), 5, 600)
        saveConfig()
        syncUI()
    end,
    -- กดปุ่มออกจาก dungeon ทันที (DungeonReturn / DungeonSealed)
    leave = function()
        local prompts = Fn.scanPrompts()
        local p = prompts.DungeonReturn or prompts.DungeonSealed
        if p then
            return firePrompt(p, Fn.promptKind(p) or "dungeon prompt")
        end
        log("leave: no DungeonReturn/DungeonSealed prompt found")
        return false, "no prompt"
    end,
    -- สั่งพิมพ์ log วินิจฉัยทันที (ใช้เช็ค remote/UI/prompt)
    diag = function()
        local prompts = Fn.scanPrompts()
        local ui = Fn.scanUI()
        Fn.diagLine(prompts, ui)
    end,
    getStatus = function()
        return ("AutoDungeon: %s index=%s tier=%s delay=%ss stay=%ss"):format(
            CFG.enabled and "on" or "off", tostring(CFG.index), tostring(CFG.tier), tostring(CFG.delaySec), tostring(CFG.staySec))
    end,
}
task.defer(syncUI)

end)()

-- ============================================================
Boot.advance(95)
-- 8) AUTO RAID / ABYSS (RaidLevels + AbyssArenas + RaidService/AbyssService)
-- ============================================================
--[[
  ใช้ข้อมูลจาก export:
    workspace.RaidLevels.<1..10>   = ด่าน raid (Tower of Hell) แต่ละชั้นมี PlayerSpawn,
                                     MobSpawns (MobSpawn), InvisibleWalls (Wall), BossSpawnLocation
    workspace.AbyssArenas.<Tower|Goblin|Island4|Island3> = arena Abyss แต่ละที่ มี AbyssSpawns
                                     (PlayerSpawn, BossSpawn, MobSpawn, HealOrb), BossSpawnLocation
    workspace.Proximity.RaidCreateParty / AbyssCreateParty / AbyssReturn = ProximityPrompt ทางเข้า/ออก
    RaidService  RF: Retry, Revive, SkipCutscene, GetLeader, GetVotes, Vote, GoToIsland, GetAlivePlayers
                 RE: AlivePlayersUpdated, RaidEnded, ChestCeremony, ScreenFade, LeaderChanged, EnemiesLeft,
                     VoteUpdated, PlayerEliminated, WaveCleared, ReviveOffer, TeleportingPlayers,
                     CurrentWave, PlayerLoaded, RaidRestarted
    AbyssService RF: PickCard, Leave, Enter, SkipCards, GetInfo, RerollCards
                 RE: CardOffer, Drops, Progress, CardPicked, BossIntro
  ลำดับการทำงาน:
    1) หา arena ที่ผู้เล่นอยู่จาก marker (PlayerSpawn / กรอบ MobSpawn+BossSpawn)
    2) อยู่นอก arena -> ไปกด ProximityPrompt ทางเข้า (RaidCreateParty / AbyssCreateParty)
    3) รอวาร์ปเข้า arena สูงสุด 20 วิ ไม่ได้ -> ลองใหม่ทุก CFG.delaySec
    4) ใน arena: หา enemy ใน workspace.Living ที่อยู่ในกรอบ arena, ตีตัวใกล้สุด (บอสก่อน),
       ไม่มีมอน -> ไปยืนจุด BossSpawnLocation/BossSpawn แล้วรอคลื่นถัดไป
    5) event: ReviveOffer -> Revive, VoteUpdated -> GetVotes + Vote, CardOffer -> PickCard(1),
       RaidEnded -> GoToIsland
    6) อยู่เกิน CFG.maxSec -> ออก (Raid: GoToIsland, Abyss: AbyssReturn / AbyssService.Leave)
]]
;(function()
local Players = game:GetService("Players")
local lp = Players.LocalPlayer

local CFG = {
    enabled = false,
    mode = "Raid",        -- "Raid" (RaidLevels) | "Abyss" (AbyssArenas)
    delaySec = 10,        -- ลองเข้าใหม่ทุกกี่วิ
    maxSec = 240,         -- อยู่ข้างในได้นานสุดกี่วิ
    autoRevive = true,    -- กด Revive เมื่อมี ReviveOffer
    autoVote = true,      -- โหวตตัวเลือกแรกเมื่อ VoteUpdated
    autoPickCard = true,  -- เลือกการ์ดใบแรกเมื่อ CardOffer (Abyss)
    autoSkipCutscene = true, -- ข้าม cutscene ตอนเข้า Raid/RaidRestarted
    raidOn = false,       -- สวิตช์แยก: Raid เปิด/ปิดเอง
    abyssOn = false,      -- สวิตช์แยก: Abyss เปิด/ปิดเอง
    autoRetry = true,     -- โหวต Retry อัตโนมัติหลังบอสตาย
    abyssReroll = false,  -- เรียก AbyssService.RerollCards ก่อนเลือกการ์ด
    abyssStopFloor = 0,   -- 0 = ไม่จำกัด, N = ออกเมื่อถึงชั้น N (เช็ค AbyssService.GetInfo)
    abyssHealPct = 50,    -- บินไปกิน HealOrb เมื่อ HP ต่ำกว่า % นี้
    swingDelay = 0.25,    -- ระยะห่างระหว่างการตี
    raidDiff = 1,         -- Eclipse Temple: ความยาก 1-5
    raidSize = 1,         -- Eclipse Temple: จำนวนคน 1-4
    abyssDiff = 1,        -- Tower Of Hell: ความยาก 1-15
    abyssSize = 1,        -- Tower Of Hell: จำนวนคน 1-4
    debug = true,
}
Addons.cfg.raid = CFG

local function saveConfig()
    if Addons.save then Addons.save() end
end

local function loadConfig()
    local data = Addons.readSection("raid")
    if not data then return end
    for k, v in pairs(data) do
        if k ~= "enabled" and CFG[k] ~= nil and type(v) == type(CFG[k]) then
            CFG[k] = v
        end
    end
end

loadConfig()
if CFG.raidOn and not CFG.abyssOn then CFG.mode = "Raid"
elseif CFG.abyssOn and not CFG.raidOn then CFG.mode = "Abyss" end
if CFG.mode ~= "Abyss" then CFG.mode = "Raid" end
CFG.enabled = ((CFG.mode == "Raid" and CFG.raidOn) or (CFG.mode == "Abyss" and CFG.abyssOn)) and true or false
CFG.delaySec = math.clamp(math.floor(tonumber(CFG.delaySec) or 10), 3, 120)
CFG.maxSec = math.clamp(math.floor(tonumber(CFG.maxSec) or 240), 30, 1800)
CFG.swingDelay = math.clamp(tonumber(CFG.swingDelay) or 0.25, 0.1, 2)
CFG.raidDiff = math.clamp(math.floor(tonumber(CFG.raidDiff) or 1), 1, 5)
CFG.raidSize = math.clamp(math.floor(tonumber(CFG.raidSize) or 1), 1, 4)
CFG.abyssDiff = math.clamp(math.floor(tonumber(CFG.abyssDiff) or 1), 1, 15)
CFG.abyssSize = math.clamp(math.floor(tonumber(CFG.abyssSize) or 1), 1, 4)
CFG.abyssStopFloor = math.clamp(math.floor(tonumber(CFG.abyssStopFloor) or 0), 0, 999)
CFG.abyssHealPct = math.clamp(math.floor(tonumber(CFG.abyssHealPct) or 50), 10, 95)

local alive = true
local busy = false
local conns = {}

local function log(s)
    print("[AutoRaid] " .. tostring(s))
end

local function dlog(s)
    if CFG.debug then log(s) end
end

local function syncUI()
    local ms = Addons.ms
    if ms and ms.refreshUI then pcall(ms.refreshUI) end
end

local function setStatus(s)
    local ms = Addons.ms
    if ms and ms.setStatus then pcall(ms.setStatus, s) end
end

local function fmt(v, depth)
    depth = depth or 0
    local tv = type(v)
    if tv == "table" then
        if depth >= 2 then return "{...}" end
        local parts = {}
        for k, x in pairs(v) do
            if #parts >= 8 then parts[#parts + 1] = "..."; break end
            parts[#parts + 1] = tostring(k) .. "=" .. fmt(x, depth + 1)
        end
        return "{" .. table.concat(parts, ",") .. "}"
    end
    if tv == "string" then
        if #v > 120 then return string.format("%q...", v:sub(1, 120)) end
        return string.format("%q", v)
    end
    return tostring(v)
end

local function invoke(service, name, ...)
    local rf = Fn.getRemote(service, name)
    if not rf then return false, "remote not found" end
    local ok, res = invokeWithTimeout(rf, 8, ...)
    return ok, res
end

------------------------------------------------------------
-- player / tools
------------------------------------------------------------
local function char() return lp.Character end
local function hrp(): any
    local c = char()
    return c and c:FindFirstChild("HumanoidRootPart")
end
local function humanoid()
    local c = char()
    return c and c:FindFirstChildOfClass("Humanoid")
end
local function playerAlive()
    local h = humanoid()
    return h ~= nil and h.Health > 0
end
local function heldTool()
    local c = char()
    return c and c:FindFirstChildOfClass("Tool")
end
local function isPickaxe(t)
    return t ~= nil and (t.Name == "Pickaxe" or tostring(t.Name):lower():find("pickaxe", 1, true) ~= nil)
end
local function isPotion(t)
    if not t then return false end
    local n = tostring(t.Name):lower()
    return n:find("potion", 1, true) ~= nil or n:find("elixir", 1, true) ~= nil or n:find("heal", 1, true) ~= nil
end
function Fn.isWeaponTool(t)
    return t ~= nil and not isPickaxe(t) and not isPotion(t)
end
local function equipWeapon()
    if Fn.isWeaponTool(heldTool()) then return true end
    for _, t in ipairs(Fn.allTools()) do
        if Fn.isWeaponTool(t) then return Fn.equipTool(t) end
    end
    return false
end

function Fn.activateTool(kind)
    local rf = Fn.getRemote("ToolService", "ToolActivated")
    if rf then invokeWithTimeout(rf, 8, kind) end
    local t = heldTool()
    if t then pcall(function() t:Activate() end) end
end


local function forceParryOn()
    local ap = Addons.parry
    if not ap or not ap.setForced then return false end
    local userOn = false
    if ap.getEnabled then
        local ok, v = pcall(ap.getEnabled)
        if ok then userOn = v and true or false end
    end
    if userOn then return false end
    local ok = pcall(ap.setForced, true, "raid")
    return ok and true or false
end
local function forceParryRestore(changed)
    if not changed then return end
    local ap = Addons.parry
    if ap and ap.setForced then pcall(ap.setForced, false, "raid") end
end

------------------------------------------------------------
-- movement
------------------------------------------------------------
local function faceTo(pos)
    local ms = Addons.ms
    if ms and ms.faceTo then ms.faceTo(pos, true) return end
    local root = hrp()
    if not root then return end
    local p = root.Position
    local flat = Vector3.new(pos.X, p.Y, pos.Z)
    if (flat - p).Magnitude > 0.1 then root.CFrame = CFrame.lookAt(p, flat) end
end

local function cancelTween()
    local ms = Addons.ms
    if ms and ms.cancelTween then pcall(ms.cancelTween) end
end

local function flyTo(targetPos, stopDist, timeout, extraCheck)
    local ms = Addons.ms
    if not (ms and ms.tweenTo) then return false end
    return ms.tweenTo(targetPos, stopDist or 4, timeout or 20, function()
        if extraCheck and not extraCheck() then return false end
        return alive and CFG.enabled and playerAlive()
    end)
end

------------------------------------------------------------
-- arena / marker scan
------------------------------------------------------------
local arenaCache, arenaCacheAt, arenaCacheKind = nil, 0, nil

function Fn.markersOf(model)
    local a = { bossSpawns = {}, mobSpawns = {}, goals = {}, healOrbs = {}, points = {} }
    local function addPart(p, list)
        if p and p:IsA("BasePart") then
            a.points[#a.points + 1] = p
            if list then
                local dup = false
                for _, x in ipairs(list) do if x == p then dup = true; break end end
                if not dup then list[#list + 1] = p end
            end
        end
        return p
    end
    local ps = model:FindFirstChild("PlayerSpawn", true)
    if ps and ps:IsA("BasePart") then
        a.playerSpawn = ps
        addPart(ps)
    end
    for _, nm in ipairs({ "BossSpawnLocation", "BossSpawn" }) do
        addPart(model:FindFirstChild(nm, true), a.bossSpawns)
    end
    -- โครงสร้างเก่า: MobSpawns/AbyssSpawns เป็น folder ลูกโดยตรง
    for _, folderName in ipairs({ "MobSpawns", "AbyssSpawns" }) do
        local f = model:FindFirstChild(folderName, true)
        if f then
            for _, c in ipairs(f:GetChildren()) do
                if c.Name == "MobSpawn" then addPart(c, a.mobSpawns) end
            end
        end
    end
    -- โครงสร้างใหม่ Eclipse Temple: RaidLevels.1.Markers.<room>.MobSpawn + BossSpawn + Goal_*
    local markers = model:FindFirstChild("Markers", true)
    if markers then
        for _, d in ipairs(markers:GetDescendants()) do
            if d:IsA("BasePart") then
                if d.Name == "MobSpawn" then
                    addPart(d, a.mobSpawns)
                elseif d.Name == "BossSpawn" then
                    addPart(d, a.bossSpawns)
                elseif d.Name:sub(1, 5) == "Goal_" then
                    addPart(d, a.goals)
                end
            end
        end
    end
    -- Abyss: HealOrb อยู่ใน AbyssSpawns
    local abyssSpawns = model:FindFirstChild("AbyssSpawns", true)
    if abyssSpawns then
        for _, c in ipairs(abyssSpawns:GetChildren()) do
            if c.Name == "HealOrb" then addPart(c, a.healOrbs) end
        end
    end
    if #a.points > 0 then
        local mn = a.points[1].Position
        local mx = mn
        for i = 2, #a.points do
            local q = a.points[i].Position
            mn = Vector3.new(math.min(mn.X, q.X), math.min(mn.Y, q.Y), math.min(mn.Z, q.Z))
            mx = Vector3.new(math.max(mx.X, q.X), math.max(mx.Y, q.Y), math.max(mx.Z, q.Z))
        end
        a.center = (mn + mx) * 0.5
        a.box = { min = mn, max = mx }
    end
    -- เรียง Goal ตามระยะจาก PlayerSpawn (ห้องเรียงเป็นเส้นตรง)
    if a.playerSpawn and #a.goals > 1 then
        local base = a.playerSpawn.Position
        table.sort(a.goals, function(g1, g2)
            return (g1.Position - base).Magnitude < (g2.Position - base).Magnitude
        end)
    end
    return a
end

function Fn.scanArenas(kind)
    local folderName = (kind == "Abyss") and "AbyssArenas" or "RaidLevels"
    local folder = workspace:FindFirstChild(folderName)
    local list = {}
    if folder then
        for _, child in ipairs(folder:GetChildren()) do
            if child:IsA("Model") or child:IsA("Folder") then
                local a = Fn.markersOf(child)
                a.kind = kind
                a.name = child.Name
                a.model = child
                list[#list + 1] = a
            end
        end
    end
    -- สำรอง: Tower of Hell เดิมอยู่ใน workspace.OldRaidLevel
    if #list == 0 and kind == "Raid" then
        local old = workspace:FindFirstChild("OldRaidLevel")
        if old then
            local a = Fn.markersOf(old)
            a.kind = kind
            a.name = "OldRaidLevel"
            a.model = old
            list[#list + 1] = a
        end
    end
    return list
end

function Fn.getArenas(kind, force)
    local now = os.clock()
    if force or not arenaCache or arenaCacheKind ~= kind or now - arenaCacheAt > 5 then
        arenaCache = Fn.scanArenas(kind)
        arenaCacheAt = now
        arenaCacheKind = kind
    end
    return arenaCache
end

function Fn.arenaAt(pos)
    if not pos then return nil end
    local list = Fn.getArenas(CFG.mode)
    for _, a in ipairs(list) do
        local b = a.box
        if b and pos.X >= b.min.X - 30 and pos.X <= b.max.X + 30
            and pos.Z >= b.min.Z - 30 and pos.Z <= b.max.Z + 30
            and pos.Y >= b.min.Y - 30 and pos.Y <= b.max.Y + 30 then
            return a
        end
    end
    for _, a in ipairs(list) do
        if a.playerSpawn and (a.playerSpawn.Position - pos).Magnitude <= 60 then return a end
    end
    return nil
end

------------------------------------------------------------
-- enemies / fight
------------------------------------------------------------
local function modelPart(m)
    if not m then return nil end
    if m:IsA("BasePart") then return m end
    local root = m:FindFirstChild("HumanoidRootPart", true)
    if root and root:IsA("BasePart") then return root end
    local lower = m:FindFirstChild("LowerTorso", true)
    if lower and lower:IsA("BasePart") then return lower end
    return m:FindFirstChildWhichIsA("BasePart", true)
end

function Fn.healthAlive(m)
    local hum = m:FindFirstChildOfClass("Humanoid")
    return hum == nil or hum.Health > 0
end

function Fn.findTarget(a, pos)
    local living = workspace:FindFirstChild("Living")
    local b = a and a.box
    if not (living and b) then return nil end
    local best, bestD = nil, math.huge
    for _, m in ipairs(living:GetChildren()) do
        if m:IsA("Model") and not Players:GetPlayerFromCharacter(m) then
            local hum = m:FindFirstChildOfClass("Humanoid")
            local p = hum and modelPart(m)
            if hum and hum.Health > 0 and p then
                local q = p.Position
                -- ขยายกรอบแค่ 30 studs: กรอบเดิม 120 ทำให้ดึงมอนนอกห้อง/นอกพื้นที่มาตีได้
                if q.X >= b.min.X - 30 and q.X <= b.max.X + 30
                    and q.Z >= b.min.Z - 30 and q.Z <= b.max.Z + 30
                    and q.Y >= b.min.Y - 30 and q.Y <= b.max.Y + 30 then
                    local d = (q - pos).Magnitude
                    local isBoss = tostring(m.Name):lower():find("boss", 1, true) ~= nil
                    local score = d * (isBoss and 0.7 or 1)
                    if score < bestD then bestD = score; best = m end
                end
            end
        end
    end
    return best
end

function Fn.waitGoal(a, pos)
    -- Raid ผีเสื้อ/Eclipse Temple: เดินตาม Goal_ ตามห้อง (Goal_Hall -> Goal_Sanctum -> ...)
    if #a.goals > 0 then
        for _, g in ipairs(a.goals) do
            if (g.Position - pos).Magnitude > 15 then return g.Position end
        end
    end
    local goal = nil
    if #a.bossSpawns > 0 then
        for _, g in ipairs(a.bossSpawns) do
            if not goal or (g.Position - pos).Magnitude < (goal.Position - pos).Magnitude then goal = g end
        end
    elseif a.playerSpawn then
        goal = a.playerSpawn
    end
    if goal then return goal.Position end
    return a.center
end

function Fn.healPos(a, pos)
    if #a.healOrbs == 0 then return nil end
    local best, bestD = nil, math.huge
    for _, h in ipairs(a.healOrbs) do
        local d = (h.Position - pos).Magnitude
        if d < bestD then best, bestD = h, d end
    end
    return best and best.Position or nil
end

function Fn.fightInArena(a)
    local parryChanged = forceParryOn()
    local okRun, errRun = pcall(function()
    local t0 = os.clock()
    local lastCheck = 0
    local lastFloorCheck = 0
    while alive and CFG.enabled do
        if os.clock() - t0 > CFG.maxSec then
            setStatus("Raid: ครบเวลาสูงสุด ออกจาก arena")
            break
        end
        -- ใช้เฉพาะโหมด Abyss (เดิมเช็คตอน Raid ด้วย ทำให้Raids โดน GetInfo ของ Abyss หลอกออก arena)
        if CFG.mode == "Abyss" and CFG.abyssStopFloor and CFG.abyssStopFloor > 0 and os.clock() - lastFloorCheck > 5 then
            lastFloorCheck = os.clock()
            local okI, info = invoke("AbyssService", "GetInfo")
            if okI then
                local fl = nil
                if type(info) == "number" then fl = info
                elseif type(info) == "table" then fl = tonumber(info.floor or info.Floor or info.currentFloor or info.CurrentFloor or info.wave or info.Wave) end
                dlog(("Abyss GetInfo floor=%s info=%s"):format(tostring(fl), fmt(info)))
                if fl and fl >= CFG.abyssStopFloor then
                    log(("Abyss reached stop floor %d >= %d -> leave"):format(fl, CFG.abyssStopFloor))
                    break
                end
            end
        end
        if not playerAlive() then
            setStatus("Raid: รอตัวละครเกิด/Revive")
            task.wait(0.5)
        else
            local root = hrp()
            if not root then
                task.wait(0.2)
            else
                local now = os.clock()
                if now - lastCheck > 1 then
                    lastCheck = now
                    local cur = Fn.arenaAt(root.Position)
                    if cur then a = cur else break end
                end
                local hum = humanoid()
                local hpPos = (hum and hum.Health < hum.MaxHealth * (CFG.abyssHealPct / 100)) and Fn.healPos(a, root.Position) or nil
                if hpPos and (hpPos - root.Position).Magnitude > 6 then
                    setStatus("Raid: HP ต่ำ ไปกิน HealOrb")
                    flyTo(hpPos, 3, 10, function()
                        local h2 = humanoid()
                        return h2 ~= nil and h2.Health >= h2.MaxHealth * 0.7
                    end)
                end
                local target = Fn.findTarget(a, root.Position)
                if target then
                    local tp = modelPart(target)
                    if tp then
                        if not equipWeapon() then
                            setStatus("Raid: ไม่มีอาวุธในกระเป๋า")
                            task.wait(0.5)
                        else
                            if (root.Position - tp.Position).Magnitude > 10 then
                                setStatus("Raid: วิ่งไปตี " .. tostring(target.Name))
                                flyTo(tp.Position, 6, 12, function()
                                    return target.Parent ~= nil and Fn.healthAlive(target)
                                end)
                            end
                            local r2 = hrp()
                            if r2 then
                                setStatus("Raid: ตี " .. tostring(target.Name))
                                faceTo(tp.Position)
                                Fn.activateTool("Weapon")
                                Fn.skillUse("Z", "SkillA", 6)
                                Fn.skillUse("X", "SkillB", 10)
                            end
                            task.wait(CFG.swingDelay)
                        end
                    else
                        task.wait(0.15)
                    end
                else
                    local goal = Fn.waitGoal(a, root.Position)
                    if goal and (goal - root.Position).Magnitude > 25 then
                        setStatus("Raid: ไปจุดบอส/จุดรวมพล")
                        flyTo(goal, 8, 15)
                    else
                        setStatus("Raid: รอมอน/บอสรอบถัดไป")
                        task.wait(0.4)
                    end
                end
            end
        end
    end
    end) -- pcall fightInArena
    -- คืน parry และยกเลิก tween เสมอ แม้ error กลางทาง
    forceParryRestore(parryChanged)
    cancelTween()
    if not okRun then
        log("fightInArena error: " .. tostring(errRun))
    end
end

------------------------------------------------------------
-- entrance / exit prompts
------------------------------------------------------------
local promptCache, promptCacheAt = {}, 0

local function firePrompt(p)
    if not p then return false end
    if type(fireproximityprompt) == "function" then
        if pcall(fireproximityprompt, p) then return true end
    end
    local ok = pcall(function()
        local old = p.HoldDuration
        p.HoldDuration = 0
        local okHold, errHold = pcall(function()
            p:InputHoldBegin()
            task.wait(0.05)
            p:InputHoldEnd()
        end)
        pcall(function() p.HoldDuration = old end)
        if not okHold then error(errHold) end
    end)
    return ok
end

function Fn.promptOf(node)
    if not node then return nil end
    if node:IsA("ProximityPrompt") then return node end
    local p = node:FindFirstChildOfClass("ProximityPrompt")
    if p then return p end
    return node:FindFirstChildWhichIsA("ProximityPrompt", true)
end

function Fn.findPrompt(names)
    local prox = workspace:FindFirstChild("Proximity")
    if prox then
        for _, nm in ipairs(names) do
            local p = Fn.promptOf(prox:FindFirstChild(nm))
            if p then return p end
        end
    end
    -- ค้นทั้ง workspace แบบมี cooldown (Proximity อาจโหลดไม่ทัน/อยู่ที่อื่น)
    if os.clock() - promptCacheAt > 10 then
        promptCacheAt = os.clock()
        promptCache = {}
        local ok, list = pcall(function() return workspace:GetDescendants() end)
        if ok and type(list) == "table" then
            for _, d in ipairs(list) do
                if d:IsA("ProximityPrompt") then
                    local anc = d.Parent
                    local depth = 0
                    while anc and depth < 4 do
                        if promptCache[anc.Name] == nil then promptCache[anc.Name] = d end
                        anc = anc.Parent
                        depth = depth + 1
                    end
                end
            end
        end
    end
    for _, nm in ipairs(names) do
        if promptCache[nm] then return promptCache[nm] end
    end
    return nil
end

function Fn.entrancePromptNames()
    if CFG.mode == "Abyss" then return { "AbyssCreateParty", "AbyssEnter" } end
    return { "RaidCreateParty" }
end

function Fn.findEntrancePrompt()
    local p = Fn.findPrompt(Fn.entrancePromptNames())
    if p then return p end
    -- สำรอง: prompt ที่ชื่อโหนดแม่มีคำว่า raid/abyss (ไม่ใช่ร้าน/ร้านค้า/เควส/ทางออก)
    local prox = workspace:FindFirstChild("Proximity")
    if prox then
        local want = (CFG.mode == "Abyss") and "abyss" or "raid"
        for _, c in ipairs(prox:GetChildren()) do
            local low = tostring(c.Name):lower()
            if low:find(want, 1, true) and not low:find("shop", 1, true)
                and not low:find("return", 1, true) and not low:find("quest", 1, true) then
                local pr = Fn.promptOf(c)
                if pr then return pr end
            end
        end
    end
    return nil
end

function Fn.tryGoRaidWaypoint()
    -- RaidCreateParty อยู่แค่ Island 4: ถ้าไม่เจอ prompt ให้ลองวาร์ปผ่าน Waypoint "Raids"
    local wp = workspace:FindFirstChild("Waypoints")
    local node = wp and wp:FindFirstChild("Raids")
    if not node then node = wp and wp:FindFirstChild("Raids", true) end
    if not node then return false end
    local ok, res = invoke("WaypointService", "RequestTeleport", "Raids")
    log(("enter: no Raid prompt -> WaypointService.RequestTeleport(Raids) ok=%s res=%s"):format(tostring(ok), fmt(res)))
    return ok
end

-- ชื่อห้อง + ค่าที่ส่งใน MatchmakingService.RF.Search(name, diff, size, 0)
-- TODO(Garnt): ยืนยันชื่อห้องจริงของ Abyss/Raid ("Tower Of Hell" / "Eclipse Temple") ว่าเซิร์ฟเวอร์รับชื่อนี้เป๊ะ
function Fn.roomSearchArgs()
    if CFG.mode == "Abyss" then
        return "Tower Of Hell", CFG.abyssDiff, CFG.abyssSize
    end
    return "Eclipse Temple", CFG.raidDiff, CFG.raidSize
end

-- สร้าง/เข้าห้องผ่าน MatchmakingService.RF.Search คืน true ถ้าเซิร์ฟเวอร์ตอบรับ
function Fn.searchRoom()
    local name, diff, size = Fn.roomSearchArgs()
    local ok, res = invoke("MatchmakingService", "Search", name, diff, size, 0)
    log(("enter: Search(%s, diff=%s, size=%s, 0) ok=%s res=%s"):format(tostring(name), tostring(diff), tostring(size), tostring(ok), fmt(res)))
    -- TODO(Garnt): Search อาจตอบ nil ทั้งที่เข้าคิวสำเร็จ — ต้องดูของจริงว่า nil หมายถึง fail หรือ accept
    return ok and res ~= false and res ~= nil, res
end

local function attemptEnter()
    local searched = Fn.searchRoom()
    if not searched then
        log("enter: Search failed -> fallback prompt")
        local prompt = Fn.findEntrancePrompt()
        if not prompt then
            if CFG.mode == "Abyss" then
                local ok, res = invoke("AbyssService", "Enter")
                log(("enter: no prompt -> AbyssService.Enter ok=%s res=%s"):format(tostring(ok), fmt(res)))
                if not ok then return false end
            else
                log(("entrance prompt not found (%s)"):format(table.concat(Fn.entrancePromptNames(), "/")))
                Fn.tryGoRaidWaypoint()
                return false
            end
        else
            local _, path = pcall(function() return prompt:GetFullName() end)
            log(("enter: fire prompt mode=%s path=%s"):format(CFG.mode, tostring(path)))
            if not firePrompt(prompt) then
                log("enter: fire prompt failed")
                return false
            end
        end
    end
    local t0 = os.clock()
    local skippedCut = false
    while alive and CFG.enabled and os.clock() - t0 < 20 do
        if CFG.mode == "Raid" and CFG.autoSkipCutscene and not skippedCut and os.clock() - t0 > 0.6 then
            skippedCut = true
            invoke("RaidService", "SkipCutscene")
        end
        if playerAlive() then
            local root = hrp()
            if root then
                local a = Fn.arenaAt(root.Position)
                if a then
                    log(("enter: inside %s %s"):format(a.kind, a.name))
                    return true
                end
            end
        end
        task.wait(0.3)
    end
    log("enter: not inside arena after 20s")
    return false
end

function Fn.exitArena()
    if CFG.mode == "Abyss" then
        local prompt = Fn.findPrompt({ "AbyssReturn" })
        if prompt and firePrompt(prompt) then
            log("exit: AbyssReturn prompt fired")
            return true
        end
        local ok, res = invoke("AbyssService", "Leave")
        log(("exit: AbyssService.Leave ok=%s res=%s"):format(tostring(ok), fmt(res)))
        return ok
    end
    local ok, res = invoke("RaidService", "GoToIsland")
    log(("exit: RaidService.GoToIsland ok=%s res=%s"):format(tostring(ok), fmt(res)))
    return ok
end

------------------------------------------------------------
-- events (RaidService / AbyssService)
------------------------------------------------------------
local hookedEvents = {}
function Fn.hookRE(service, name, fn)
    local key = tostring(service) .. "." .. tostring(name)
    local old = hookedEvents[key]
    if old then
        -- ยังต่ออยู่ = ต่อไว้แล้ว; หลุดไปแล้ว (เช่น หลัง teleport) = ต่อใหม่
        if old.Connected ~= false then return true end
        hookedEvents[key] = nil
    end
    local ev = Fn.getRemote(service, name)
    if not (ev and ev:IsA("RemoteEvent")) then return false end
    local ok, c = pcall(function() return ev.OnClientEvent:Connect(fn) end)
    if ok and c then
        conns[#conns + 1] = c
        hookedEvents[key] = c
        return true
    end
    return false
end

local voteBusyUntil = 0
function Fn.autoVote()
    if not (alive and CFG.enabled and CFG.mode == "Raid") then return end
    if os.clock() < voteBusyUntil then return end
    voteBusyUntil = os.clock() + 3
    local ok, votes = invoke("RaidService", "GetVotes")
    log(("GetVotes ok=%s res=%s"):format(tostring(ok), fmt(votes)))
    -- เลือกตัวเลือกแรกแบบ deterministic (เรียง key ตัวเลขจากน้อยไปมาก)
    -- เดิม for pairs สุ่มลำดับ ทำให้โหวตไม่แน่นอน; ถ้าไม่มี key ตัวเลขให้ fallback เป็น 1
    local choice = 1
    if type(votes) == "table" then
        local nums = {}
        for k, v in pairs(votes) do
            if type(k) == "number" and type(v) ~= "boolean" then nums[#nums + 1] = k end
        end
        if #nums > 0 then
            table.sort(nums)
            choice = nums[1]
        else
            -- เผื่อ key เป็น string ตัวเลข เช่น "1", "2"
            local strNums = {}
            for k, v in pairs(votes) do
                local n = type(k) == "string" and tonumber(k) or nil
                if n and type(v) ~= "boolean" then strNums[#strNums + 1] = n end
            end
            if #strNums > 0 then
                table.sort(strNums)
                choice = strNums[1]
            end
        end
    end
    local ok2, res2 = invoke("RaidService", "Vote", choice)
    log(("Vote(%s) ok=%s res=%s"):format(tostring(choice), tostring(ok2), fmt(res2)))
end

local cardBusyUntil = 0
function Fn.autoPickCard()
    if os.clock() < cardBusyUntil then return end
    cardBusyUntil = os.clock() + 1.5
    if CFG.abyssReroll then
        local okR, resR = invoke("AbyssService", "RerollCards")
        log(("RerollCards ok=%s res=%s"):format(tostring(okR), fmt(resR)))
        task.wait(0.6)
    end
    local okInfo, info = invoke("AbyssService", "GetInfo")
    dlog(("GetInfo ok=%s res=%s"):format(tostring(okInfo), fmt(info)))
    local ok, res = invoke("AbyssService", "PickCard", 1)
    log(("PickCard(1) ok=%s res=%s"):format(tostring(ok), fmt(res)))
end

function Fn.hookEvents()
    Fn.hookRE("RaidService", "ReviveOffer", function(...)
        if not (alive and CFG.enabled and CFG.mode == "Raid") then return end
        dlog("event RaidService.ReviveOffer " .. fmt({ ... }))
        if CFG.autoRevive then
            task.delay(1, function()
                if not (alive and CFG.enabled and CFG.mode == "Raid") then return end
                local ok, res = invoke("RaidService", "Revive")
                log(("Revive ok=%s res=%s"):format(tostring(ok), fmt(res)))
            end)
        end
    end)
    Fn.hookRE("RaidService", "VoteUpdated", function(...)
        if not (alive and CFG.enabled and CFG.mode == "Raid") then return end
        dlog("event RaidService.VoteUpdated")
        if CFG.autoVote then task.delay(0.5, Fn.autoVote) end
    end)
    Fn.hookRE("RaidService", "RaidEnded", function(...)
        if not (alive and CFG.enabled and CFG.mode == "Raid") then return end
        dlog("event RaidService.RaidEnded " .. fmt({ ... }))
        task.delay(2, function()
            if not (alive and CFG.enabled and CFG.mode == "Raid") then return end
            local root = hrp()
            if root and Fn.arenaAt(root.Position) then Fn.exitArena() end
        end)
    end)
    Fn.hookRE("AbyssService", "CardOffer", function(...)
        if not (alive and CFG.enabled and CFG.mode == "Abyss") then return end
        dlog("event AbyssService.CardOffer " .. fmt({ ... }))
        if CFG.autoPickCard then task.delay(0.8, Fn.autoPickCard) end
    end)
    Fn.hookRE("RaidService", "RaidRestarted", function(...)
        if not (alive and CFG.enabled and CFG.mode == "Raid") then return end
        dlog("event RaidService.RaidRestarted")
        task.delay(0.5, function()
            if alive and CFG.enabled and CFG.mode == "Raid" and CFG.autoSkipCutscene then invoke("RaidService", "SkipCutscene") end
        end)
    end)
    Fn.hookRE("RaidService", "WaveCleared", function(...)
        if not (alive and CFG.enabled and CFG.mode == "Raid") then return end
        dlog("event RaidService.WaveCleared " .. fmt({ ... }))
    end)
    Fn.hookRE("RaidService", "CurrentWave", function(...)
        if not (alive and CFG.enabled and CFG.mode == "Raid") then return end
        dlog("event RaidService.CurrentWave " .. fmt({ ... }))
    end)
end

Fn.hookEvents()

------------------------------------------------------------
-- other addon coordination
------------------------------------------------------------
-- ไม่รวม dungeonBusy: ถ้าเปิดทั้งคู่ raid ทำงานก่อน dungeon จะรอเอง (กัน deadlock)
local function otherAddonBusy()
    if sellRunning or sellBusy then return true end
    local af = Addons.forge
    if af and af.isBusy and af.isBusy() then return true end
    local ap = Addons.potion
    if ap and ap.isBusy and ap.isBusy() then return true end
    local ab = Addons.boss
    if ab then
        local ok, v = pcall(function()
            if ab.isBusy and ab.isBusy() then return true end
            if ab.isWarping and ab.isWarping() then return true end
            return false
        end)
        if ok and v then return true end
    end
    local ac = Addons.comet
    local cfn = ac and (ac.hasComet or ac.isActive)
    if cfn then
        local ok, v = pcall(cfn)
        if ok and v then return true end
    end
    local as = Addons.santa
    if as and as.hasGift then
        local ok, v = pcall(as.hasGift)
        if ok and v then return true end
    end
    return false
end

function Fn.diag()
    log(("diag mode=%s enabled=%s delay=%s max=%s"):format(CFG.mode, tostring(CFG.enabled), tostring(CFG.delaySec), tostring(CFG.maxSec)))
    local list = Fn.getArenas(CFG.mode, true)
    log(("diag arenas[%s] found=%d"):format(CFG.mode, #list))
    for _, a in ipairs(list) do
        local c = a.center
        log(("  arena %s spawn=%s boss=%d mob=%d goal=%d heal=%d center=%s"):format(
            tostring(a.name), tostring(a.playerSpawn ~= nil), #a.bossSpawns, #a.mobSpawns, #a.goals, #a.healOrbs,
            c and ("%.1f,%.1f,%.1f"):format(c.X, c.Y, c.Z) or "nil"))
    end
    for _, def in ipairs({ { "MatchmakingService", "Search" }, { "RaidService", "Retry" }, { "RaidService", "Revive" }, { "RaidService", "SkipCutscene" },
        { "RaidService", "GetLeader" }, { "RaidService", "GetVotes" }, { "RaidService", "Vote" },
        { "RaidService", "GoToIsland" }, { "RaidService", "GetAlivePlayers" },
        { "AbyssService", "PickCard" }, { "AbyssService", "Leave" }, { "AbyssService", "Enter" },
        { "AbyssService", "SkipCards" }, { "AbyssService", "GetInfo" }, { "AbyssService", "RerollCards" },
        { "RaidService", "RaidEnded" }, { "RaidService", "ReviveOffer" }, { "RaidService", "VoteUpdated" },
        { "AbyssService", "CardOffer" } }) do
        local r = Fn.getRemote(def[1], def[2])
        log(("  remote %s.%s=%s"):format(def[1], def[2], tostring(r ~= nil)))
    end
    local prompt = Fn.findEntrancePrompt()
    log("  entrance prompt=" .. tostring(prompt ~= nil))
    local root = hrp()
    local a = root and Fn.arenaAt(root.Position)
    log("  now inside=" .. tostring(a ~= nil) .. " arena=" .. tostring(a and a.name))
end

------------------------------------------------------------
-- main loop
------------------------------------------------------------
task.spawn(function()
    if not Boot.waitReady() then return end
    local wasOn = false
    local nextAt = 0
    local lastHookTry = 0
    while alive do
        -- remote event อาจโหลดช้า: ลองผูก hook ซ้ำทุก 5 วิ (hookRE ข้ามตัวที่ผูกแล้ว)
        if os.clock() - lastHookTry >= 5 then
            lastHookTry = os.clock()
            pcall(Fn.hookEvents)
        end
        if not CFG.enabled then
            if wasOn then log("disabled") end
            wasOn = false
            busy = false
            nextAt = 0
            task.wait(0.3)
        elseif otherAddonBusy() then
            busy = false
            task.wait(0.3)
        else
            if not wasOn then
                wasOn = true
                nextAt = 0
                log(("enabled mode=%s delay=%ss max=%ss"):format(CFG.mode, tostring(CFG.delaySec), tostring(CFG.maxSec)))
            end
            local root = hrp()
            local a = root and Fn.arenaAt(root.Position)
            if a then
                if not playerAlive() then
                    busy = false
                    setStatus("Raid: รอตัวละครเกิด")
                    task.wait(0.5)
                else
                    busy = true
                    setStatus(("Raid: อยู่ใน %s %s"):format(a.kind, a.name))
                    local ok, err
                    ok, err = pcall(Fn.fightInArena, a)
                    if not ok then log("fight error: " .. tostring(err)) end
                    local r2 = hrp()
                    -- ออกจาก arena หลังสู้จบเสมอ แม้ผู้ใช้ปิด addon ระหว่างสู้ (ไม่งั้นตัวค้างใน arena)
                    if alive and r2 and Fn.arenaAt(r2.Position) then
                        Fn.exitArena()
                        task.wait(1.5)
                    end
                    busy = false
                    nextAt = os.clock() + CFG.delaySec
                    task.wait(0.3)
                end
            elseif os.clock() >= nextAt then
                busy = true
                local ok, err = pcall(attemptEnter)
                busy = false
                if not ok then log("enter error: " .. tostring(err)) end
                nextAt = os.clock() + CFG.delaySec
                task.wait(0.3)
            else
                busy = false
                task.wait(0.4)
            end
        end
    end
end)

Addons.raid = {
    stop = function()
        alive = false
        busy = false
        forceParryRestore(true)
        cancelTween()
        for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
        conns = {}
        for k in pairs(hookedEvents) do hookedEvents[k] = nil end
    end,
    isActive = function()
        return alive and CFG.enabled == true
    end,
    isBusy = function()
        return alive and CFG.enabled == true and busy
    end,
    getEnabled = function() return CFG.enabled end,
    getRaidEnabled = function() return CFG.raidOn == true end,
    getAbyssEnabled = function() return CFG.abyssOn == true end,
    setRaidEnabled = function(v)
        CFG.raidOn = v and true or false
        if CFG.raidOn then CFG.abyssOn = false; CFG.mode = "Raid" end
        CFG.enabled = ((CFG.mode == "Raid" and CFG.raidOn) or (CFG.mode == "Abyss" and CFG.abyssOn)) and true or false
        if not CFG.enabled then busy = false end
        log(("%s mode=%s raid=%s abyss=%s"):format(CFG.enabled and "enabled" or "disabled", CFG.mode, tostring(CFG.raidOn), tostring(CFG.abyssOn)))
        saveConfig()
        syncUI()
    end,
    setAbyssEnabled = function(v)
        CFG.abyssOn = v and true or false
        if CFG.abyssOn then CFG.raidOn = false; CFG.mode = "Abyss" end
        CFG.enabled = ((CFG.mode == "Raid" and CFG.raidOn) or (CFG.mode == "Abyss" and CFG.abyssOn)) and true or false
        if not CFG.enabled then busy = false end
        log(("%s mode=%s raid=%s abyss=%s"):format(CFG.enabled and "enabled" or "disabled", CFG.mode, tostring(CFG.raidOn), tostring(CFG.abyssOn)))
        saveConfig()
        syncUI()
    end,
    setFrostboundEnabled = function(v)
        if Addons.frostbound and Addons.frostbound.setEnabled then
            pcall(Addons.frostbound.setEnabled, v and true or false)
        end
        saveConfig()
        syncUI()
    end,
    getFrostboundEnabled = function()
        if Addons.frostbound and Addons.frostbound.isEnabled then
            local ok, r = pcall(Addons.frostbound.isEnabled)
            if ok then return r == true end
        end
        return false
    end,
    setAutoRetry = function(v) CFG.autoRetry = v and true or false; saveConfig(); syncUI() end,
    getAutoRetry = function() return CFG.autoRetry == true end,
    -- ใช้กับ AutoMulti: เปิด/ปิดโหมดปัจจุบัน
    setEnabled = function(v)
        if CFG.mode == "Abyss" then
            CFG.abyssOn = v and true or false
            if CFG.abyssOn then CFG.raidOn = false end
        else
            CFG.raidOn = v and true or false
            if CFG.raidOn then CFG.abyssOn = false end
        end
        CFG.enabled = ((CFG.mode == "Raid" and CFG.raidOn) or (CFG.mode == "Abyss" and CFG.abyssOn)) and true or false
        if not CFG.enabled then busy = false end
        if CFG.enabled then log(("enabled mode=%s"):format(CFG.mode)) end
        saveConfig()
        syncUI()
    end,
    getMode = function() return CFG.mode end,
    setMode = function(v)
        CFG.mode = (v == "Abyss") and "Abyss" or "Raid"
        arenaCache = nil
        CFG.enabled = ((CFG.mode == "Raid" and CFG.raidOn) or (CFG.mode == "Abyss" and CFG.abyssOn)) and true or false
        if not CFG.enabled then busy = false end
        saveConfig()
        syncUI()
    end,
    getDelay = function() return CFG.delaySec end,
    setDelay = function(v)
        CFG.delaySec = math.clamp(math.floor(tonumber(v) or CFG.delaySec), 3, 120)
        saveConfig()
        syncUI()
    end,
    getMaxSec = function() return CFG.maxSec end,
    setMaxSec = function(v)
        CFG.maxSec = math.clamp(math.floor(tonumber(v) or CFG.maxSec), 30, 1800)
        saveConfig()
        syncUI()
    end,
    getRaidDiff = function() return CFG.raidDiff end,
    setRaidDiff = function(v)
        CFG.raidDiff = math.clamp(math.floor(tonumber(v) or CFG.raidDiff), 1, 5)
        saveConfig()
        syncUI()
    end,
    getRaidSize = function() return CFG.raidSize end,
    setRaidSize = function(v)
        CFG.raidSize = math.clamp(math.floor(tonumber(v) or CFG.raidSize), 1, 4)
        saveConfig()
        syncUI()
    end,
    getAbyssDiff = function() return CFG.abyssDiff end,
    setAbyssDiff = function(v)
        CFG.abyssDiff = math.clamp(math.floor(tonumber(v) or CFG.abyssDiff), 1, 15)
        saveConfig()
        syncUI()
    end,
    getAbyssSize = function() return CFG.abyssSize end,
    setAbyssSize = function(v)
        CFG.abyssSize = math.clamp(math.floor(tonumber(v) or CFG.abyssSize), 1, 4)
        saveConfig()
        syncUI()
    end,
    getRevive = function() return CFG.autoRevive end,
    setRevive = function(v) CFG.autoRevive = v and true or false; saveConfig(); syncUI() end,
    getVote = function() return CFG.autoVote end,
    setVote = function(v) CFG.autoVote = v and true or false; saveConfig(); syncUI() end,
    getSkipCutscene = function() return CFG.autoSkipCutscene end,
    setSkipCutscene = function(v) CFG.autoSkipCutscene = v and true or false; saveConfig(); syncUI() end,
    getAbyssPick = function() return CFG.autoPickCard end,
    setAbyssPick = function(v) CFG.autoPickCard = v and true or false; saveConfig(); syncUI() end,
    getAbyssReroll = function() return CFG.abyssReroll end,
    setAbyssReroll = function(v) CFG.abyssReroll = v and true or false; saveConfig(); syncUI() end,
    getAbyssStopFloor = function() return CFG.abyssStopFloor end,
    setAbyssStopFloor = function(v)
        CFG.abyssStopFloor = math.clamp(math.floor(tonumber(v) or CFG.abyssStopFloor), 0, 999)
        saveConfig()
        syncUI()
    end,
    getAbyssHealPct = function() return CFG.abyssHealPct end,
    setAbyssHealPct = function(v)
        CFG.abyssHealPct = math.clamp(math.floor(tonumber(v) or CFG.abyssHealPct), 10, 95)
        saveConfig()
        syncUI()
    end,
    leave = Fn.exitArena,
    diag = Fn.diag,
    getStatus = function()
        return ("AutoRaid: %s mode=%s delay=%ss max=%ss"):format(
            CFG.enabled and "on" or "off", CFG.mode, tostring(CFG.delaySec), tostring(CFG.maxSec))
    end,
}
task.defer(syncUI)

end)()

-- ============================================================
Boot.advance(96)
-- 9) AUTO EXTRAS (Mastery / Craft / Guild / EventChest / Accessory / Enhance / Restart warn)
-- ============================================================

;(function()
local CFG = {
    intervalSec = 60,
    mastery = false,
    craft = false,
    guild = false,
    eventChest = false,
    accessory = false,
    enhance = false,
    enhanceMinChance = 0.5,
    runes = false,
    sealFailStack = false,
    restartWarn = false,
    debug = false,
}
Addons.cfg.extras = CFG

local function saveConfig()
    if Addons.save then Addons.save() end
end

local function loadConfig()
    local data = Addons.readSection("extras")
    if not data then return end
    for k, v in pairs(data) do
        if CFG[k] ~= nil and type(v) == type(CFG[k]) then CFG[k] = v end
    end
end

loadConfig()
CFG.intervalSec = math.clamp(math.floor(tonumber(CFG.intervalSec) or 60), 15, 600)
CFG.enhanceMinChance = math.clamp(tonumber(CFG.enhanceMinChance) or 0.5, 0.05, 1)

local alive = true
local lastRestartWarn = 0
local inflight = {}
function Fn.runExclusive(key, fn)
    if inflight[key] then return false, key .. " already running" end
    inflight[key] = true
    local ok, a, b = pcall(fn)
    inflight[key] = nil
    if not ok then return false, "error: " .. tostring(a) end
    return a, b
end

local function log(s)
    print("[AutoExtras] " .. tostring(s))
end

local function dlog(s)
    if CFG.debug then log(s) end
end

local function syncUI()
    local ms = Addons.ms
    if ms and ms.refreshUI then pcall(ms.refreshUI) end
end

local function fmt(v, depth)
    depth = depth or 0
    local tv = type(v)
    if tv == "table" then
        if depth >= 1 then return "{...}" end
        local parts = {}
        for k, x in pairs(v) do
            if #parts >= 6 then parts[#parts + 1] = "..."; break end
            parts[#parts + 1] = tostring(k) .. "=" .. fmt(x, depth + 1)
        end
        return "{" .. table.concat(parts, ",") .. "}"
    end
    if tv == "string" and #v > 80 then return string.format("%q...", v:sub(1, 80)) end
    return tostring(v)
end

local function invoke(service, name, ...)
    local rf = Fn.getRemote(service, name)
    if not rf then return false, "remote not found" end
    local ok, res = invokeWithTimeout(rf, 8, ...)
    if ok then return true, res end
    return false, res
end

-- เก็บ id/ชื่อ จากผลลัพธ์ remote (รองรับ table/list/set)
function Fn.collectIds(res, onlyGuid)
    local out, seen = {}, {}
    local function add(v)
        if type(v) == "string" or type(v) == "number" then
            local key = tostring(v)
            if key ~= "" and not seen[key] then
                seen[key] = true
                out[#out + 1] = v
            end
        elseif type(v) == "table" then
            if onlyGuid then
                local g = v.guid or v.GUID or v.itemGuid or v.ItemGUID or v.id or v.Id
                if g ~= nil then add(g) end
            else
                local id = v.id or v.Id or v.guid or v.GUID or v.chestId or v.ChestId or v.name or v.Name
                if id ~= nil then add(id) end
            end
        end
    end
    if type(res) == "table" then
        for k, v in pairs(res) do
            if type(k) == "number" then add(v)
            elseif type(v) == true then add(k)
            elseif type(v) == "table" then
                if onlyGuid then add(v) elseif type(v) ~= "function" then add(v) end
            end
        end
    end
    return out
end

function Fn.chanceValue(res)
    local c = res
    if type(res) == "table" then
        c = res.chance or res.Chance or res.successChance or res.SuccessChance or res.probability or res.Probability
    end
    if type(c) == "number" then
        if c > 1 then c = c / 100 end
        return c
    end
    return nil
end

function Fn.runMastery()
    local okC, resC = invoke("MasteryService", "Claim")
    task.wait(0.2)
    local okD, resD = invoke("MasteryService", "UseDouble")
    return (okC or okD), ("Mastery Claim ok=%s UseDouble ok=%s res=%s"):format(tostring(okC), tostring(okD), fmt(resD or resC))
end

function Fn.runCraft()
    local ok, res = invoke("OreCraftService", "CheckCraftCompletions")
    return ok, ("OreCraft CheckCraftCompletions ok=%s res=%s"):format(tostring(ok), fmt(res))
end

function Fn.runGuild()
    local okH, resH = invoke("GuildService", "HandleRequest")
    task.wait(0.2)
    local okA, resA = invoke("GuildService", "AnswerInvite", true)
    task.wait(0.2)
    local okB, resB = invoke("GuildService", "ActivateBuff")
    return (okH or okA or okB), ("Guild HandleRequest ok=%s AnswerInvite ok=%s ActivateBuff ok=%s res=%s"):format(
        tostring(okH), tostring(okA), tostring(okB), fmt(resB or resA or resH))
end

function Fn.runEventChest()
    local ok, res = invoke("SignatureEventService", "GetChests")
    if not ok then return false, "GetChests failed res=" .. fmt(res) end
    local ids = Fn.collectIds(res, false)
    if #ids == 0 then return true, "GetChests no chests" end
    local claimed = 0
    for _, id in ipairs(ids) do
        if not alive then break end
        local okC, resC = invoke("SignatureEventService", "ClaimChest", id)
        if okC then claimed = claimed + 1 end
        dlog(("ClaimChest %s ok=%s res=%s"):format(fmt(id), tostring(okC), fmt(resC)))
        task.wait(0.2)
    end
    return claimed > 0, ("EventChest claimed %d/%d"):format(claimed, #ids)
end

function Fn.runAccessory()
    local ok, res = invoke("AccessoryService", "OpenChest")
    if not ok then
        -- หมดเวลา = อาจเปิดไปแล้วแต่เซิร์ฟเวอร์ตอบช้า: ห้ามยิง UseChest ซ้ำ (จะเปิดซองซ้ำ/เปลืองของ)
        if res == "timeout" then
            return false, "Accessory OpenChest timeout -> skip UseChest"
        end
        local ok2, res2 = invoke("AccessoryService", "UseChest")
        return ok2, ("Accessory OpenChest ok=false UseChest ok=%s res=%s"):format(tostring(ok2), fmt(res2))
    end
    return ok, ("Accessory OpenChest ok=%s res=%s"):format(tostring(ok), fmt(res))
end

function Fn.runRunes()
    local okS, state = invoke("RunesmithService", "GetState")
    if okS then dlog(("Runesmith GetState res=%s"):format(fmt(state))) end
    local okP, price = invoke("RuneService", "GetPriceInfo")
    dlog(("Rune GetPriceInfo ok=%s res=%s"):format(tostring(okP), fmt(price)))
    local candidates = {}
    if okS and type(state) == "table" then
        local function scan(tbl, depth)
            if depth > 3 or type(tbl) ~= "table" then return end
            if (tbl.guid or tbl.GUID or tbl.itemGuid or tbl.ItemGUID) and (tbl.runeId or tbl.RuneId or tbl.id or tbl.Id) then
                candidates[#candidates + 1] = tbl
            end
            for _, v in pairs(tbl) do
                if type(v) == "table" then scan(v, depth + 1) end
            end
        end
        scan(state, 0)
    end
    if #candidates == 0 then
        return true, ("runes scan only (no attach candidate parsed) stateOk=%s priceOk=%s"):format(tostring(okS), tostring(okP))
    end
    local acted = 0
    for _, c in ipairs(candidates) do
        if acted >= 2 or not alive then break end
        local runeId = c.runeId or c.RuneId or c.id or c.Id
        local equipGuid = c.guid or c.GUID or c.itemGuid or c.ItemGUID
        local args = { runeId, equipGuid }
        local slot = c.slot or c.Slot
        if slot ~= nil then table.insert(args, slot) end
        local ok, res = invoke("RuneService", "PurchaseAttach", table.unpack(args))
        log(("PurchaseAttach(%s) ok=%s res=%s"):format(fmt(args), tostring(ok), fmt(res)))
        acted = acted + 1
        task.wait(0.4)
    end
    return acted > 0, ("Runes attach attempted=%d"):format(acted)
end

function Fn.runEnhance()
    local ok, res = invoke("EnhanceService", "GetUpgradeRequirements")
    if not ok or type(res) ~= "table" then
        return false, ("Enhance no requirements ok=%s res=%s"):format(tostring(ok), fmt(res))
    end
    local ids = Fn.collectIds(res, true)
    local acted = 0
    for _, id in ipairs(ids) do
        if acted >= 3 or not alive then break end
        local okCh, chRes = invoke("EnhanceService", "CalculateSuccessChance", id)
        local ch = okCh and Fn.chanceValue(chRes) or nil
        if ch and ch >= CFG.enhanceMinChance then
            if CFG.sealFailStack and ch < 1 then
                local okS, resS = invoke("EnhanceService", "SealFailStack", id)
                dlog(("SealFailStack(%s) ok=%s res=%s"):format(fmt(id), tostring(okS), fmt(resS)))
            end
            local okE, resE = invoke("EnhanceService", "EnhanceEquipment", id)
            log(("EnhanceEquipment(%s) chance=%.2f ok=%s res=%s"):format(fmt(id), ch, tostring(okE), fmt(resE)))
            acted = acted + 1
            task.wait(0.5)
        else
            dlog(("skip %s chance=%s"):format(fmt(id), tostring(ch)))
        end
    end
    return acted > 0, ("Enhance items=%d acted=%d minChance=%.2f"):format(#ids, acted, CFG.enhanceMinChance)
end

function Fn.runRestartWarn()
    local ok, res = invoke("ServerRestartService", "Active")
    local active = ok and res ~= nil and res ~= false
    if active and os.clock() - lastRestartWarn > 30 then
        lastRestartWarn = os.clock()
        log("ServerRestartService.Active = " .. fmt(res))
    end
    return ok, ("Restart Active ok=%s res=%s"):format(tostring(ok), fmt(res))
end

local TASKS = {
    { key = "mastery", label = "Mastery", enabled = function() return CFG.mastery end, run = Fn.runMastery },
    { key = "craft", label = "Craft", enabled = function() return CFG.craft end, run = Fn.runCraft },
    { key = "guild", label = "Guild", enabled = function() return CFG.guild end, run = Fn.runGuild },
    { key = "eventChest", label = "EventChest", enabled = function() return CFG.eventChest end, run = Fn.runEventChest },
    { key = "accessory", label = "Accessory", enabled = function() return CFG.accessory end, run = Fn.runAccessory },
    { key = "enhance", label = "Enhance", enabled = function() return CFG.enhance end, run = Fn.runEnhance },
    { key = "runes", label = "Runes", enabled = function() return CFG.runes end, run = Fn.runRunes },
    { key = "restartWarn", label = "RestartWarn", enabled = function() return CFG.restartWarn end, run = Fn.runRestartWarn },
}

task.spawn(function()
    if not Boot.waitReady() then return end
    local nextAt, wasOn = {}, {}
    while alive do
        local now = os.clock()
        for _, taskDef in ipairs(TASKS) do
            if not alive then break end
            if not taskDef.enabled() then
                wasOn[taskDef.key] = false
                nextAt[taskDef.key] = nil
            else
                if not wasOn[taskDef.key] then
                    wasOn[taskDef.key] = true
                    nextAt[taskDef.key] = now
                end
                if now >= (nextAt[taskDef.key] or 0) then
                    nextAt[taskDef.key] = now + CFG.intervalSec
                    local okRun, success, msg = Fn.runExclusive(taskDef.key, taskDef.run)
                    if CFG.debug then
                        if okRun then
                            log(("%s -> %s"):format(taskDef.label, tostring(msg)))
                        else
                            log(("%s error: %s"):format(taskDef.label, tostring(success)))
                        end
                    elseif okRun and success then
                        log(("%s -> %s"):format(taskDef.label, tostring(msg)))
                    end
                end
            end
        end
        task.wait(0.5)
    end
end)

Addons.extras = {
    stop = function()
        alive = false
    end,
    getMastery = function() return CFG.mastery end,
    setMastery = function(v) CFG.mastery = v and true or false; saveConfig(); syncUI() end,
    getCraft = function() return CFG.craft end,
    setCraft = function(v) CFG.craft = v and true or false; saveConfig(); syncUI() end,
    getGuild = function() return CFG.guild end,
    setGuild = function(v) CFG.guild = v and true or false; saveConfig(); syncUI() end,
    getEventChest = function() return CFG.eventChest end,
    setEventChest = function(v) CFG.eventChest = v and true or false; saveConfig(); syncUI() end,
    getAccessory = function() return CFG.accessory end,
    setAccessory = function(v) CFG.accessory = v and true or false; saveConfig(); syncUI() end,
    getEnhance = function() return CFG.enhance end,
    setEnhance = function(v) CFG.enhance = v and true or false; saveConfig(); syncUI() end,
    getEnhanceMinChance = function() return CFG.enhanceMinChance end,
    setEnhanceMinChance = function(v)
        CFG.enhanceMinChance = math.clamp(tonumber(v) or CFG.enhanceMinChance, 0.05, 1)
        saveConfig()
        syncUI()
    end,
    getRunes = function() return CFG.runes end,
    setRunes = function(v) CFG.runes = v and true or false; saveConfig(); syncUI() end,
    getSealFailStack = function() return CFG.sealFailStack end,
    setSealFailStack = function(v) CFG.sealFailStack = v and true or false; saveConfig(); syncUI() end,
    claimCraftNow = function() local ok, msg = Fn.runExclusive("craft", Fn.runCraft); return ok, msg end,
    enhanceNow = function() local ok, msg = Fn.runExclusive("enhance", Fn.runEnhance); return ok, msg end,
    runesNow = function() local ok, msg = Fn.runExclusive("runes", Fn.runRunes); return ok, msg end,
    getRestartWarn = function() return CFG.restartWarn end,
    setRestartWarn = function(v) CFG.restartWarn = v and true or false; saveConfig(); syncUI() end,
    getInterval = function() return CFG.intervalSec end,
    setInterval = function(v)
        CFG.intervalSec = math.clamp(math.floor(tonumber(v) or CFG.intervalSec), 15, 600)
        saveConfig()
        syncUI()
    end,
    getStatus = function()
        local parts = {}
        if CFG.mastery then parts[#parts + 1] = "Mastery" end
        if CFG.craft then parts[#parts + 1] = "Craft" end
        if CFG.guild then parts[#parts + 1] = "Guild" end
        if CFG.eventChest then parts[#parts + 1] = "EventChest" end
        if CFG.accessory then parts[#parts + 1] = "Accessory" end
        if CFG.enhance then parts[#parts + 1] = "Enhance" end
        if CFG.runes then parts[#parts + 1] = "Runes" end
        if CFG.sealFailStack then parts[#parts + 1] = "SealFailStack" end
        if CFG.restartWarn then parts[#parts + 1] = "RestartWarn" end
        return "AutoExtras: " .. (#parts > 0 and table.concat(parts, ", ") or "off")
    end,
}
task.defer(syncUI)

end)()

-- ============================================================
Boot.advance(97)
-- 10) MULTI-ACTIVITY (สลับ Abyss <-> Dungeon ตามเวลา)
-- ============================================================
;(function()
local CFG = {
    enabled = false,
    abyssMin = 10,
    dungeonMin = 10,
}
Addons.cfg.multi = CFG

local function saveConfig()
    if Addons.save then Addons.save() end
end

local function loadConfig()
    local data = Addons.readSection("multi")
    if not data then return end
    for k, v in pairs(data) do
        if k ~= "enabled" and CFG[k] ~= nil and type(v) == type(CFG[k]) then CFG[k] = v end
    end
end
loadConfig()
CFG.abyssMin = math.clamp(math.floor(tonumber(CFG.abyssMin) or 10), 1, 180)
CFG.dungeonMin = math.clamp(math.floor(tonumber(CFG.dungeonMin) or 10), 1, 180)

local alive = true

local function log(s)
    print("[AutoMulti] " .. tostring(s))
end

local function syncUI()
    local ms = Addons.ms
    if ms and ms.refreshUI then pcall(ms.refreshUI) end
end

function Fn.probe(fn)
    if type(fn) ~= "function" then return false end
    local ok, v = pcall(fn)
    return ok and v == true
end

function Fn.applyPhase(phase)
    local r, d = Addons.raid, Addons.dungeon
    if phase == "abyss" then
        -- ออกจาก dungeon ที่กำลังทำอยู่ก่อนปิดสวิตช์ (ไม่งั้นตัวค้างในดันเจี้ยนแล้ว Abyss เข้าไม่ได้)
        if d and Fn.probe(d.isBusy) and d.leave then
            local okL, resL = pcall(d.leave)
            log("leave dungeon before switch ok=" .. tostring(okL) .. " " .. tostring(resL))
            task.wait(1)
        end
        if r and (Fn.probe(r.isBusy) or (Fn.probe(r.getEnabled) and r.getMode and r.getMode() == "Raid")) and r.leave then
            local okL, resL = pcall(r.leave)
            log("leave raid before switch ok=" .. tostring(okL) .. " " .. tostring(resL))
            task.wait(1)
        end
        if d and d.setEnabled then pcall(d.setEnabled, false) end
        if r and r.setAbyssEnabled then pcall(r.setAbyssEnabled, true)
        elseif r and r.setMode then pcall(r.setMode, "Abyss"); if r.setEnabled then pcall(r.setEnabled, true) end end
    else
        -- ออกจาก Abyss/Raid ที่กำลังทำอยู่ก่อนปิดสวิตช์ แล้วค่อยเปิด Dungeon
        if r and (Fn.probe(r.isBusy) or Fn.probe(r.getEnabled)) and r.leave then
            local okL, resL = pcall(r.leave)
            log("leave raid/abyss before switch ok=" .. tostring(okL) .. " " .. tostring(resL))
            task.wait(1)
        end
        if r and r.setRaidEnabled then pcall(r.setRaidEnabled, false); if r.setAbyssEnabled then pcall(r.setAbyssEnabled, false) end
        elseif r and r.setEnabled then pcall(r.setEnabled, false) end
        if d and d.setEnabled then pcall(d.setEnabled, true) end
    end
    if Addons.save then pcall(Addons.save) end
    log("phase=" .. phase)
end

task.spawn(function()
    if not Boot.waitReady() then return end
    local phase, phaseEndsAt, wasOn = nil, 0, false
    while alive do
        if not CFG.enabled then
            if wasOn then log("disabled") end
            wasOn = false
            phase = nil
            task.wait(1)
        else
            local now = os.clock()
            if not wasOn then wasOn = true; phase = nil end
            if not phase or now >= phaseEndsAt then
                phase = (phase == "abyss") and "dungeon" or "abyss"
                phaseEndsAt = now + (phase == "abyss" and CFG.abyssMin or CFG.dungeonMin) * 60
                Fn.applyPhase(phase)
            end
            task.wait(1)
        end
    end
end)

Addons.multi = {
    stop = function() alive = false end,
    getEnabled = function() return CFG.enabled end,
    setEnabled = function(v)
        CFG.enabled = v and true or false
        if CFG.enabled then log(("enabled abyss=%dm dungeon=%dm"):format(CFG.abyssMin, CFG.dungeonMin)) end
        saveConfig()
        syncUI()
    end,
    getAbyssMin = function() return CFG.abyssMin end,
    setAbyssMin = function(v)
        CFG.abyssMin = math.clamp(math.floor(tonumber(v) or CFG.abyssMin), 1, 180)
        saveConfig()
        syncUI()
    end,
    getDungeonMin = function() return CFG.dungeonMin end,
    setDungeonMin = function(v)
        CFG.dungeonMin = math.clamp(math.floor(tonumber(v) or CFG.dungeonMin), 1, 180)
        saveConfig()
        syncUI()
    end,
    getStatus = function()
        return ("AutoMulti: %s abyss=%dm dungeon=%dm"):format(CFG.enabled and "on" or "off", CFG.abyssMin, CFG.dungeonMin)
    end,
}
task.defer(syncUI)

end)()

-- ============================================================
Boot.advance(98)
-- 11) AUTO REROLL RACE (RaceService.RF.Reroll + Sell.RaceUI)
-- ============================================================
;(function()
local Players = game:GetService("Players")
local lp = Players.LocalPlayer

local CFG = {
    enabled = false,
    targets = {},          -- ชื่อเผ่าที่ต้องการ (ว่าง = สุ่มไปเรื่อย ๆ)
    rerollArg = "Krampus", -- argument ที่ 1 (fallback ถ้ายังไม่ได้เลือกเผ่าเป้าหมาย; ค่า default ที่เกมส่ง)
    delaySec = 0.8,        -- รอหลัง reroll ก่อนเช็คผล/รอบถัดไป
    debug = true,
}
Addons.cfg.race = CFG

local function saveConfig()
    if Addons.save then Addons.save() end
end

local function loadConfig()
    local data = Addons.readSection("race")
    if not data then return end
    for k, v in pairs(data) do
        -- ข้าม enabled: เปิดสวิตช์ที่เซฟไว้ไม่ควรทำให้รันเองตอนโหลด
        if k ~= "enabled" and CFG[k] ~= nil and type(v) == type(CFG[k]) then CFG[k] = v end
    end
end
loadConfig()
if type(CFG.targets) ~= "table" then CFG.targets = {} end
CFG.delaySec = math.clamp(tonumber(CFG.delaySec) or 0.8, 0.1, 10)
if type(CFG.rerollArg) ~= "string" or CFG.rerollArg == "" then CFG.rerollArg = "Krampus" end
if CFG.rerollArg == "Human" then CFG.rerollArg = "Krampus" end -- ค่า default เก่าที่เซฟไว้ (v0.6.16) -> ค่า default ที่เกมส่งจริง

local alive = true
local busy = false
local lastRace = nil

local function log(s)
    print("[AutoRace] " .. tostring(s))
end

local function setStatus(s)
    local ms = Addons.ms
    if ms and ms.setStatus then pcall(ms.setStatus, s) end
end

-- ข้อความผ่านระบบภาษา (TEXT TH/EN) ผ่าน Addons.ms.getText
local function msg(key, ...)
    local ms = Addons.ms
    local s = ms and ms.getText and ms.getText(key)
    if type(s) ~= "string" then s = key end
    if select("#", ...) > 0 then return string.format(s, ...) end
    return s
end

local function syncUI()
    local ms = Addons.ms
    if ms and ms.refreshUI then pcall(ms.refreshUI) end
end

function Fn.raceUI()
    local pg = lp:FindFirstChild("PlayerGui")
    local sell = pg and pg:FindFirstChild("Sell")
    return sell and sell:FindFirstChild("RaceUI")
end

function Fn.trim(s)
    return (tostring(s or ""):gsub("^%s+", ""):gsub("%s+$", ""))
end

function Fn.readText(obj)
    if not obj then return nil end
    local ok, v = pcall(function() return obj.ContentText end)
    if ok and type(v) == "string" and Fn.trim(v) ~= "" then return Fn.trim(v) end
    ok, v = pcall(function() return obj.Text end)
    if ok and type(v) == "string" and Fn.trim(v) ~= "" then return Fn.trim(v) end
    ok, v = pcall(function() return obj.Value end)
    if ok and type(v) == "string" and Fn.trim(v) ~= "" then return Fn.trim(v) end
    local okD, desc = pcall(function() return obj:GetDescendants() end)
    if okD and type(desc) == "table" then
        for _, d in ipairs(desc) do
            if d:IsA("TextLabel") or d:IsA("TextButton") then
                local ok2, t = pcall(function() return d.ContentText end)
                if not (ok2 and type(t) == "string" and Fn.trim(t) ~= "") then
                    ok2, t = pcall(function() return d.Text end)
                end
                if ok2 and type(t) == "string" and Fn.trim(t) ~= "" then return Fn.trim(t) end
            elseif d:IsA("StringValue") and Fn.trim(d.Value) ~= "" then
                return Fn.trim(d.Value)
            end
        end
    end
    return nil
end

-- ตัด tag RichText ของเกมออก เช่น '<font color="rgb(123,189,246)">Undead</font>' -> "Undead"
function Fn.stripRich(s)
    return Fn.trim((tostring(s or ""):gsub("<[^>]+>", "")))
end

-- อ่านเผ่าปัจจุบันจาก Sell.RaceUI.CurrentRace (ContentText/Text/Value/attribute)
function Fn.currentRace()
    local ui = Fn.raceUI()
    if not ui then return nil end
    local cur = ui:FindFirstChild("CurrentRace") or ui:FindFirstChild("CurrentRace", true)
    if not cur then return nil end
    local txt = Fn.readText(cur)
    if txt then
        txt = Fn.stripRich(txt)
        -- ตัด prefix เช่น "Race: Human" / "เผ่า: Human"
        local after = txt:match("[:：]%s*(.+)$")
        if after and Fn.trim(after) ~= "" then txt = Fn.trim(after) end
        if txt ~= "" then return txt end
    end
    local okA, attr = pcall(function() return cur:GetAttribute("Race") or cur:GetAttribute("Value") or cur:GetAttribute("CurrentRace") end)
    if okA and type(attr) == "string" and Fn.trim(attr) ~= "" then return Fn.trim(attr) end
    return nil
end

-- อ่านรายชื่อเผ่าจาก Sell.RaceUI.RaceMain.RaceList
-- เรียงตาม % โอกาสที่เกมเขียนบนป้าย (เช่น "Human (34.3%)" -> "Krampus (0.1%)")
-- = เผ่าธรรมดา -> แรร์ โดยไม่ต้องมีข้อมูล rarity ตรง ๆ
function Fn.getRaceList()
    local names, seen, chance = {}, {}, {}
    local function add(n, pct)
        n = Fn.trim(n)
        if n == "" or #n > 40 then return end
        if n:lower():find("template", 1, true) or n:lower() == "racelist" then return end
        if not seen[n] then seen[n] = true; names[#names + 1] = n end
        if pct and not chance[n] then chance[n] = pct end
    end
    local ui = Fn.raceUI()
    if not ui then return names end
    local main = ui:FindFirstChild("RaceMain") or ui:FindFirstChild("RaceMain", true)
    local list = main and (main:FindFirstChild("RaceList") or main:FindFirstChild("RaceList", true))
    if not list then return names end
    local okD, desc = pcall(function() return list:GetDescendants() end)
    if okD and type(desc) == "table" then
        for _, d in ipairs(desc) do
            if d:IsA("TextLabel") or d:IsA("TextButton") then
                local t = Fn.readText(d)
                if t then
                    -- ตัดวงเล็บรายละเอียด เช่น "Krampus (0.1%)" -> "Krampus" + เก็บ 0.1 ไว้เรียงลำดับ
                    local base = t:match("^([^%(]+)") or t
                    local pct = tonumber(t:match("%((%d+%.?%d*)%s*%%"))
                    add(base, pct)
                end
            elseif d:IsA("StringValue") then
                -- เดิมเช็คซ้อนอยู่ใต้ TextLabel ทำให้ StringValue ไม่เคยถูกอ่าน
                add(d.Value)
            end
        end
    end
    if #names == 0 then
        -- ไม่มีข้อความ: ใช้ชื่อลูกในลิสต์
        for _, c in ipairs(list:GetChildren()) do
            if c.Name ~= "" and not c.Name:match("^%d+$") then add(c.Name) end
        end
    end
    table.sort(names, function(a, b)
        local ca, cb = chance[a] or -1, chance[b] or -1
        if ca ~= cb then return ca > cb end -- % สูง = ธรรมดา อยู่ก่อน
        return a:lower() < b:lower()
    end)
    return names
end

function Fn.normRace(s)
    return Fn.trim(s):lower()
end

function Fn.isTargetRace(race)
    if not race then return false end
    local nr = Fn.normRace(race)
    for _, t in ipairs(CFG.targets) do
        if Fn.normRace(t) == nr then return true end
    end
    return false
end

function Fn.parseReturned(ret)
    local function clean(s)
        if type(s) ~= "string" then return nil end
        s = Fn.stripRich(s)
        if s == "" then return nil end
        return s
    end
    local v1 = clean(ret)
    if v1 then return v1 end
    if type(ret) == "table" then
        for _, v in ipairs(ret) do
            local s = clean(v)
            if s then return s end
        end
        for _, v in pairs(ret) do
            local s = clean(v)
            if s then return s end
        end
    end
    return nil
end

function Fn.pickArg1()
    -- เกมเรียก Reroll(arg1, currentRace) — trace จริง: เผ่าปัจจุบัน Vampire + ไม่เลือกในลิสต์ -> {"Krampus","Vampire"} -> {"Undead"}
    -- เผ่าปัจจุบัน Undead + ไม่เลือกในลิสต์ -> {"Krampus","Undead"} -> {"Elf"}
    -- arg1 = เผ่าที่เลือก/เป้าหมาย (default ของเกมคือ "Krampus" = ตัวแรกในลิสต์) ใช้ตัวแรกใน CFG.targets ก่อน
    for _, t in ipairs(CFG.targets) do
        local v = Fn.trim(t)
        if v ~= "" then return v end
    end
    local v = Fn.trim(CFG.rerollArg)
    if v ~= "" then return v end
    return "Krampus"
end

-- เรียก Reroll 1 ครั้ง: args = { arg1, currentRace } (arg2 ต้องเป็นเผ่าปัจจุบัน ไม่งั้นเซิร์ฟเวอร์คืน nil)
function Fn.rerollOnce()
    if busy then return false, lastRace, "busy" end
    busy = true
    local okFind, remote = pcall(Addons.findKnitRemote, "RaceService", "Reroll")
    if not (okFind and remote) then
        busy = false
        log("RaceService.RF.Reroll not found")
        return false, nil, "no remote"
    end
    local cur = Fn.currentRace() or lastRace or ""
    local arg1 = Fn.pickArg1()
    local args = { arg1, cur }
    local okCall, ret = invokeWithTimeout(remote, 8, table.unpack(args))
    if not okCall then
        busy = false
        log("reroll error: " .. tostring(ret))
        return false, nil, tostring(ret)
    end
    local returned = Fn.parseReturned(ret)
    task.wait(math.clamp(tonumber(CFG.delaySec) or 0.8, 0.1, 10) * (0.8 + math.random() * 0.4))
    -- ค่าที่ remote คืนมา (เช่น {"Undead"}) เชื่อถือได้กว่า UI จึงอ่านตัวนี้ก่อน
    local after = returned or Fn.currentRace() or lastRace
    lastRace = after
    busy = false
    log(("reroll args={%s,%s} ret=%s returned=%s current=%s"):format(tostring(arg1), tostring(cur), tostring(ret), tostring(returned), tostring(after)))
    return true, after, returned
end

task.spawn(function()
    if not Boot.waitReady() then return end
    while alive do
        if not CFG.enabled then
            busy = false
            task.wait(0.25)
        else
            local ok, race, extra = Fn.rerollOnce()
            if not alive or not CFG.enabled then
                -- ถูกปิดระหว่างรอ
            elseif not ok then
                setStatus(msg("raceStatusError", tostring(extra)))
                task.wait(1)
            else
                local shown = race or extra
                if Fn.isTargetRace(shown) then
                    log("target race obtained: " .. tostring(shown))
                    setStatus(msg("raceStatusGot", tostring(shown)))
                    CFG.enabled = false
                    saveConfig()
                    syncUI()
                    task.wait(0.3)
                else
                    setStatus(msg("raceStatusRolling", tostring(shown or "?")))
                    task.wait(math.clamp(tonumber(CFG.delaySec) or 0.8, 0.1, 10))
                end
            end
        end
    end
end)

Addons.race = {
    stop = function()
        alive = false
        busy = false
    end,
    isEnabled = function() return alive and CFG.enabled == true end,
    isBusy = function() return alive and CFG.enabled == true and busy == true end,
    getEnabled = function() return CFG.enabled end,
    setEnabled = function(v)
        CFG.enabled = v and true or false
        if CFG.enabled then log("enabled") else busy = false; log("disabled") end
        saveConfig()
        syncUI()
    end,
    getTargets = function() return CFG.targets end,
    setTargets = function(list)
        local out, seen = {}, {}
        if type(list) == "table" then
            for _, v in ipairs(list) do
                if type(v) == "string" and Fn.trim(v) ~= "" and not seen[v] then
                    seen[v] = true
                    out[#out + 1] = v
                end
            end
        end
        CFG.targets = out
        saveConfig()
        syncUI()
    end,
    setArg = function(v)
        if type(v) == "string" and Fn.trim(v) ~= "" then CFG.rerollArg = Fn.trim(v) end
    end,
    getArg = function() return CFG.rerollArg end,
    setDelay = function(v)
        CFG.delaySec = math.clamp(tonumber(v) or CFG.delaySec, 0.1, 10)
    end,
    getDelay = function() return CFG.delaySec end,
    getCurrentRace = function() return Fn.currentRace() or lastRace end,
    getRaceList = function() return Fn.getRaceList() end,
    refresh = function() return Fn.getRaceList() end,
    rerollOnce = function()
        local ok, race, extra = Fn.rerollOnce()
        return ok, race or extra
    end,
    getStatus = function()
        return ("AutoRace: %s targets=%d last=%s"):format(CFG.enabled and "on" or "off", #CFG.targets, tostring(lastRace))
    end,
}
task.defer(syncUI)

end)()

Boot.advance(99)
-- ใช้ค่าสวิตช์ที่เซฟไว้ใน config หลัก (แยกอิสระจาก Start Farm)
task.defer(function()
    if Boot.cancelled then return end
    local ok, err = pcall(function()
    if Addons.dungeon and Addons.dungeon.setEnabled then pcall(Addons.dungeon.setEnabled, CFG.autoDungeon == true) end
    if Addons.raid then
        if Addons.raid.setRaidEnabled then pcall(Addons.raid.setRaidEnabled, CFG.autoRaid == true) end
        if Addons.raid.setAbyssEnabled then pcall(Addons.raid.setAbyssEnabled, CFG.autoAbyss == true) end
        if Addons.raid.setRaidDiff then pcall(Addons.raid.setRaidDiff, CFG.raidDiff or 1) end
        if Addons.raid.setRaidSize then pcall(Addons.raid.setRaidSize, CFG.raidSize or 1) end
        if Addons.raid.setAbyssDiff then pcall(Addons.raid.setAbyssDiff, CFG.abyssDiff or 1) end
        if Addons.raid.setAbyssSize then pcall(Addons.raid.setAbyssSize, CFG.abyssSize or 1) end
    end
    if Addons.frostbound then
        if Addons.frostbound.setDifficulty then pcall(Addons.frostbound.setDifficulty, CFG.frostboundDifficulty or 2) end
        if Addons.frostbound.setPartySize then pcall(Addons.frostbound.setPartySize, CFG.frostboundPartySize or 1) end
        if Addons.frostbound.setSleighMobRadius then pcall(Addons.frostbound.setSleighMobRadius, CFG.frostboundSleighRadius or 10) end
        if Addons.frostbound.setAutoRetry then pcall(Addons.frostbound.setAutoRetry, CFG.frostboundAutoRetry ~= false) end
        if Addons.frostbound.setEnabled then pcall(Addons.frostbound.setEnabled, CFG.autoFrostbound == true) end
    end
    if Addons.multi and Addons.multi.setEnabled then pcall(Addons.multi.setEnabled, CFG.autoMulti == true) end
    if Addons.race then
        if Addons.race.setTargets and type(CFG.raceTargets) == "table" then pcall(Addons.race.setTargets, CFG.raceTargets) end
        if Addons.race.setArg and type(CFG.raceRerollArg) == "string" then pcall(Addons.race.setArg, CFG.raceRerollArg) end
        if Addons.race.setDelay and tonumber(CFG.raceRerollDelay) then pcall(Addons.race.setDelay, CFG.raceRerollDelay) end
        if Addons.race.setEnabled then pcall(Addons.race.setEnabled, CFG.autoRerollRace == true) end
    end
    if Addons.noclip and Addons.noclip.setEnabled then pcall(Addons.noclip.setEnabled, CFG.noclip == true) end
    if Addons.ms and Addons.ms.refreshUI then Addons.ms.refreshUI() end
    end)
    if ok then Boot.finish() else Boot.fail(err) end
end)
end
local ok, err = xpcall(initializeScript, debug.traceback)
if not ok then Boot.fail(err) end
