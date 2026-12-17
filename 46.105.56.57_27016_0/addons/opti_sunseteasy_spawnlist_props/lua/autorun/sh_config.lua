-- oink.industries
-- lua source: addons/opti_sunseteasy_spawnlist_props/lua/autorun/sh_config.lua
-- Ce fichier ne contient que des donnees de menu (listes de props) utilisees
-- uniquement cote client. Inutile de le parser / garder en RAM sur le serveur.
if SERVER then return end

KAT_PROPTABS = KAT_PROPTABS or {}

-- Nom de l'onglet dans le menu de spawn
KAT_PROPTABS.tabName = "PROPS EASY RP"

-- Icon de l'onglet dans le menu de spawn
KAT_PROPTABS.tabIcon = "flags16/fr.png"

-- Chargement progressif : nombre d'icones de props creees par frame a l'ouverture
-- d'une categorie. Plus c'est bas, plus c'est fluide mais long a finir d'afficher ;
-- plus c'est haut, plus ca remplit vite mais ca peut saccader. 25 est un bon compromis.
KAT_PROPTABS.loadBatch = 10

-- Categories du spawn menu. https://heyter.github.io/js-famfamfam-search pour les icones
KAT_PROPTABS.sections = {
    ["Nouveau Props RP"] = {
        icon = "icon16/brick.png",
        props = {
    "models/dorian_/props/sideboardl3.mdl",
    "models/dorian_/props/sideboardl2.mdl",
    "models/dorian_/props/sideboardl.mdl",
    "models/dorian_/props/shelffloorm.mdl",
    "models/dorian_/props/din_table3.mdl",
    "models/dorian_/props/din_table2.mdl",
    "models/dorian_/props/din_table.mdl",
    "models/dorian_/props/din_chair.mdl",
    "models/dorian_/props/coffee_machine.mdl",
    "models/dorian_/props/bed_double9.mdl",
    "models/dorian_/props/bed_chestdrawer.mdl",
    "models/dorian_/props/bathtub.mdl",
    "models/dorian_/props/avunitm.mdl",
    "models/dorian_/props/avunit2.mdl",
    "models/dorian_/props/tre_bed1.mdl",
    "models/dorian_/props/towerfan.mdl",
    "models/dorian_/props/tissues.mdl",
    "models/dorian_/props/tableplace.mdl",
    "models/dorian_/props/speakerDock.mdl",
    "models/dorian_/props/smallbookshelf.mdl",
    "models/dorian_/props/sideunit.mdl",
    "models/dorian_/props/sideboard.mdl",
    "models/dorian_/props/pouf.mdl",
    "models/dorian_/props/offshelf.mdl",
    "models/dorian_/props/officedesk005.mdl",
    "models/dorian_/props/officedesk004.mdl",
    "models/dorian_/props/officedesk003.mdl",
    "models/dorian_/props/m_console.mdl",
    "models/dorian_/props/msoncabinet.mdl",
    "models/dorian_/props/mbdresser.mdl",
    "models/dorian_/props/mbbedmess.mdl",
    "models/dorian_/props/maindesk.mdl",
    "models/dorian_/props/lowtable.mdl",
    "models/dorian_/props/fruitbowl.mdl",
    "models/dorian_/props/flag.mdl",
    "models/dorian_/props/filedraw.mdl",
    "models/dorian_/props/filecablow.mdl",
    "models/dorian_/props/filecabdark01.mdl",
    "models/dorian_/props/filecab.mdl",
    "models/dorian_/props/diningtable.mdl",
    "models/dorian_/props/dinetblereplace.mdl",
    "models/dorian_/props/dineeames.mdl",
    "models/dorian_/props/dinechair.mdl",
    "models/dorian_/props/bedsidetable.mdl",
    "models/dorian_/props/armoire.mdl",
    "models/dorian_/props/oscillator2.mdl",
    "models/dorian_/props/oscillator.mdl",
    "models/dorian_/props/oscillator4.mdl",
    "models/dorian_/props/oscillator3.mdl",
    "models/dorian_/props/microscope.mdl",
    "models/dorian_/props/centrifuge.mdl",
    "models/dorian_/props/centrifuge2.mdl",
    "models/dorian_/props/medicalbed.mdl",
    "models/dorian_/props/medbin.mdl",
    "models/dorian_/props/couch_2.mdl",
    "models/dorian_/props/couch_3.mdl",
    "models/dorian_/props/barrier4.mdl",
    "models/dorian_/props/wheel_balancer.mdl",
    "models/dorian_/props/welder.mdl",
    "models/dorian_/props/transmission.mdl",
    "models/dorian_/props/torque_wrench.mdl",
    "models/dorian_/props/nail_gun.mdl",
    "models/dorian_/props/lathe.mdl",
    "models/dorian_/props/jackhammer.mdl",
    "models/dorian_/props/engine_hois.mdl",
    "models/dorian_/props/drill_3.mdl",
    "models/dorian_/props/drill_2.mdl",
    "models/dorian_/props/drill.mdl",
    "models/dorian_/props/cutter_wood.mdl",
    "models/dorian_/props/cutter.mdl",
    "models/dorian_/props/circular_saw.mdl",
    "models/dorian_/props/car_jack.mdl",
    "models/dorian_/props/bench_vice.mdl",
    "models/dorian_/props/bench_grind.mdl",
    "models/dorian_/props/axel_stand.mdl",
    "models/dorian_/props/cone.mdl",
    "models/dorian_/props/barrierconc2.mdl",
    "models/dorian_/props/whisk.mdl",
    "models/dorian_/props/wheelchair.mdl",
    "models/dorian_/props/watercooler.mdl",
    "models/dorian_/props/waterbottle.mdl",
    "models/dorian_/props/washingbasket.mdl",
    "models/dorian_/props/washer3.mdl",
    "models/dorian_/props/washer2.mdl",
    "models/dorian_/props/washer.mdl",
    "models/dorian_/props/voltmeter.mdl",
    "models/dorian_/props/vertdrill.mdl",
    "models/dorian_/props/vacuum.mdl",
    "models/dorian_/props/utensil.mdl",
    "models/dorian_/props/tvcam.mdl",
    "models/dorian_/props/tv5.mdl",
    "models/dorian_/props/tv4.mdl",
    "models/dorian_/props/tv3.mdl",
    "models/dorian_/props/tv2.mdl",
    "models/dorian_/props/tv.mdl",
    "models/dorian_/props/tumbler.mdl",
    "models/dorian_/props/trailer.mdl",
    "models/dorian_/props/towelrail.mdl",
    "models/dorian_/props/torch.mdl",
    "models/dorian_/props/toothpaste.mdl",
    "models/dorian_/props/toothbrush.mdl",
    "models/dorian_/props/tool_bench2.mdl",
    "models/dorian_/props/tool_bench.mdl",
    "models/dorian_/props/toiletsoap.mdl",
    "models/dorian_/props/toiletroll.mdl",
    "models/dorian_/props/toiletbrush.mdl",
    "models/dorian_/props/toilet.mdl",
    "models/dorian_/props/toaster.mdl",
    "models/dorian_/props/teaurn.mdl",
    "models/dorian_/props/tablesaw.mdl",
    "models/dorian_/props/table2.mdl",
    "models/dorian_/props/table.mdl",
    "models/dorian_/props/supplies2.mdl",
    "models/dorian_/props/supplies.mdl",
    "models/dorian_/props/suitcase2.mdl",
    "models/dorian_/props/suitcase.mdl",
    "models/dorian_/props/speaker.mdl",
    "models/dorian_/props/sofa2.mdl",
    "models/dorian_/props/sofa.mdl",
    "models/dorian_/props/soapdisp.mdl",
    "models/dorian_/props/sink4.mdl",
    "models/dorian_/props/sink3.mdl",
    "models/dorian_/props/sink2.mdl",
    "models/dorian_/props/sink.mdl",
    "models/dorian_/props/sewingmachine.mdl",
    "models/dorian_/props/server.mdl",
    "models/dorian_/props/seat.mdl",
    "models/dorian_/props/screw.mdl",
    "models/dorian_/props/safe.mdl",
    "models/dorian_/props/roll.mdl",
    "models/dorian_/props/remote.mdl",
    "models/dorian_/props/printer3.mdl",
    "models/dorian_/props/printer2.mdl",
    "models/dorian_/props/printer.mdl",
    "models/dorian_/props/print.mdl",
    "models/dorian_/props/pot4.mdl",
    "models/dorian_/props/pot3.mdl",
    "models/dorian_/props/pot2.mdl",
    "models/dorian_/props/pot.mdl",
    "models/dorian_/props/player.mdl",
    "models/dorian_/props/plate2.mdl",
    "models/dorian_/props/plate.mdl",
    "models/dorian_/props/phone3.mdl",
    "models/dorian_/props/phone2.mdl",
    "models/dorian_/props/phone.mdl",
    "models/dorian_/props/pestle.mdl",
    "models/dorian_/props/pen.mdl",
    "models/dorian_/props/pcheadset.mdl",
    "models/dorian_/props/pc2.mdl",
    "models/dorian_/props/pc.mdl",
    "models/dorian_/props/papershredder.mdl",
    "models/dorian_/props/paperbox3.mdl",
    "models/dorian_/props/paperbox2.mdl",
    "models/dorian_/props/paperbox.mdl",
    "models/dorian_/props/pan.mdl",
    "models/dorian_/props/officetab.mdl",
    "models/dorian_/props/officedesk.mdl",
    "models/dorian_/props/officebox.mdl",
    "models/dorian_/props/offchair2.mdl",
    "models/dorian_/props/offchair.mdl",
    "models/dorian_/props/mug2.mdl",
    "models/dorian_/props/mug.mdl",
    "models/dorian_/props/mouse.mdl",
    "models/dorian_/props/mountedprojector.mdl",
    "models/dorian_/props/monitor.mdl",
    "models/dorian_/props/micro3.mdl",
    "models/dorian_/props/micro2.mdl",
    "models/dorian_/props/micro.mdl",
    "models/dorian_/props/medicalcrate2.mdl",
    "models/dorian_/props/medicalcrate.mdl",
    "models/dorian_/props/laptop2.mdl",
    "models/dorian_/props/laptop.mdl",
    "models/dorian_/props/knifestand.mdl",
    "models/dorian_/props/kniferack.mdl",
    "models/dorian_/props/knife.mdl",
    "models/dorian_/props/kitchjuicer.mdl",
    "models/dorian_/props/keyboard3.mdl",
    "models/dorian_/props/keyboard2.mdl",
    "models/dorian_/props/keyboard.mdl",
    "models/dorian_/props/kettle2.mdl",
    "models/dorian_/props/kettle.mdl",
    "models/dorian_/props/juicersroot.mdl",
    "models/dorian_/props/jar.mdl",
    "models/dorian_/props/iron.mdl",
    "models/dorian_/props/highendchair.mdl",
    "models/dorian_/props/hifi.mdl",
    "models/dorian_/props/harddrive.mdl",
    "models/dorian_/props/handdry2.mdl",
    "models/dorian_/props/handdry.mdl",
    "models/dorian_/props/grater.mdl",
    "models/dorian_/props/ghetto.mdl",
    "models/dorian_/props/generator2.mdl",
    "models/dorian_/props/generator.mdl",
    "models/dorian_/props/fry.mdl",
    "models/dorian_/props/fridge4.mdl",
    "models/dorian_/props/fridge3.mdl",
    "models/dorian_/props/fridge2.mdl",
    "models/dorian_/props/fridge.mdl",
    "models/dorian_/props/fountain.mdl",
    "models/dorian_/props/foodprocess.mdl",
    "models/dorian_/props/folder5.mdl",
    "models/dorian_/props/folder4.mdl",
    "models/dorian_/props/folder3.mdl",
    "models/dorian_/props/folder2.mdl",
    "models/dorian_/props/folder.mdl",
    "models/dorian_/props/fagpacket.mdl",
    "models/dorian_/props/extinguisher2.mdl",
    "models/dorian_/props/extinguisher.mdl",
    "models/dorian_/props/elecheater.mdl",
    "models/dorian_/props/elecbox.mdl",
    "models/dorian_/props/duffelbag.mdl",
    "models/dorian_/props/dryer.mdl",
    "models/dorian_/props/djdeck.mdl",
    "models/dorian_/props/desktidy.mdl",
    "models/dorian_/props/desk.mdl",
    "models/dorian_/props/dart.mdl",
    "models/dorian_/props/crate.mdl",
    "models/dorian_/props/couch_1.mdl",
    "models/dorian_/props/couch5.mdl",
    "models/dorian_/props/couch4.mdl",
    "models/dorian_/props/couch3.mdl",
    "models/dorian_/props/couch2.mdl",
    "models/dorian_/props/couch.mdl",
    "models/dorian_/props/cottonbuds.mdl",
    "models/dorian_/props/copier.mdl",
    "models/dorian_/props/cooker.mdl",
    "models/dorian_/props/cone4.mdl",
    "models/dorian_/props/cone3.mdl",
    "models/dorian_/props/cone2.mdl",
    "models/dorian_/props/coffin.mdl",
    "models/dorian_/props/coffeecup.mdl",
    "models/dorian_/props/coffee.mdl",
    "models/dorian_/props/clipboard.mdl",
    "models/dorian_/props/cleaver.mdl",
    "models/dorian_/props/ciggy.mdl",
    "models/dorian_/props/chop.mdl",
    "models/dorian_/props/chair6.mdl",
    "models/dorian_/props/chair5.mdl",
    "models/dorian_/props/chair4.mdl",
    "models/dorian_/props/chair3.mdl",
    "models/dorian_/props/chair2.mdl",
    "models/dorian_/props/chair.mdl",
    "models/dorian_/props/cdstorage.mdl",
    "models/dorian_/props/cashcase.mdl",
    "models/dorian_/props/cash2.mdl",
    "models/dorian_/props/cash.mdl",
    "models/dorian_/props/case.mdl",
    "models/dorian_/props/camera3.mdl",
    "models/dorian_/props/camera2.mdl",
    "models/dorian_/props/camera.mdl",
    "models/dorian_/props/cam5.mdl",
    "models/dorian_/props/cabinet.mdl",
    "models/dorian_/props/breadbox.mdl",
    "models/dorian_/props/bowl.mdl",
    "models/dorian_/props/boombox.mdl",
    "models/dorian_/props/boardtable.mdl",
    "models/dorian_/props/blowtorch.mdl",
    "models/dorian_/props/binder.mdl",
    "models/dorian_/props/billbrd.mdl",
    "models/dorian_/props/bike.mdl",
    "models/dorian_/props/beerbox.mdl",
    "models/dorian_/props/beddog.mdl",
    "models/dorian_/props/bed7.mdl",
    "models/dorian_/props/bed6.mdl",
    "models/dorian_/props/bed5.mdl",
    "models/dorian_/props/bed.mdl",
    "models/dorian_/props/battery2.mdl",
    "models/dorian_/props/battery.mdl",
    "models/dorian_/props/barrier5.mdl",
    "models/dorian_/props/barrier3.mdl",
    "models/dorian_/props/barrier2.mdl",
    "models/dorian_/props/barrier.mdl",
    "models/dorian_/props/barrierconc.mdl",
    "models/dorian_/props/barfridge3.mdl",
    "models/dorian_/props/barfridge.mdl",
    "models/dorian_/props/bagpickup.mdl",
    "models/dorian_/props/ammobox3.mdl",
    "models/dorian_/props/ammobox2.mdl",
    "models/dorian_/props/ammobox1.mdl",
    "models/dorian_/props/aircon.mdl",
    "models/dorian_/props/bed_double8.mdl",
    "models/dorian_/props/stn_chairarm.mdl",
    "models/dorian_/props/sideboardl5.mdl",
    "models/dorian_/props/sideboardl4.mdl"
        }
    },
    ["Construction"] = {
        icon = "icon16/text_align_justify.png",
        props = {
    "models/hunter_expanded/doorway/doorwaydouble3x3x025.mdl",
    "models/hunter_expanded/doorway/doorway3x3x025.mdl",
	"models/hunter_expanded/doorway/jailcell.mdl",
    "models/hunter_expanded/window/window2x3x025.mdl",
	"models/hunter_expanded/window/blastwindow.mdl",
	"models/hunter_expanded/window/jailwindow.mdl"
        }
    },
    ["Props Roleplay"] = {
        icon = "icon16/brick.png",
        props = {
            "models/asylum/asylum.mdl",
    "models/barbotage/barbotage.mdl",
    "models/black velvet/black velvet.mdl",
    "models/bloody mary/bloody mary.mdl",
    "models/brandy/brandy.mdl",
    "models/brandy fizz/brandy fizz.mdl",
    "models/caipirinha/caipirinha.mdl",
    "models/cape codder/cape codder.mdl",
    "models/chicago fizz/chicago fizz.mdl",
    "models/cliquet/cliquet.mdl",
    "models/cosmopolitan/cosmopolitan.mdl",
    "models/daquiri/daquiri.mdl",
    "models/dead man's hand/dead man's hand.mdl",
    "models/death in the afternoon/death in the afternoon.mdl",
    "models/de_vegas/card_table.mdl",
    "models/el presidente/el presidente.mdl",
    "models/env/decor/gents_display/gents_display.mdl",
    "models/env/decor/plant_decofern/plant_decofern.mdl",
    "models/env/decor/tall_plant_b/tall_plant_b.mdl",
    "models/env/decor/vous_display/vous_display.mdl",
    "models/env/furniture/bed_andrea/bed_andrea_1st.mdl",
    "models/env/furniture/bed_secondclass/beddouble_group.mdl",
    "models/env/furniture/bstoolred/bstoolred.mdl",
    "models/env/furniture/decosofa_wood/decosofa_wood_dou.mdl",
    "models/env/furniture/ensuite1_bath/ensuite1_bath.mdl",
    "models/env/furniture/ensuite1_sink/ensuite1_sink.mdl",
    "models/env/furniture/ensuite1_toilet/ensuite1_toilet.mdl",
    "models/env/furniture/ensuite1_toilet/ensuite1_toilet_b.mdl",
    "models/env/furniture/largedesk/largedesk.mdl",
    "models/env/furniture/pool_recliner/pool_recliner.mdl",
    "models/env/furniture/shower/shower.mdl",
    "models/env/furniture/showerbase/showerbase.mdl",
    "models/env/furniture/square_sink/sink_double.mdl",
    "models/env/furniture/square_sink/sink_merged_b.mdl",
    "models/env/furniture/wc_double_cupboard/wc_double_cupboard.mdl",
    "models/env/lighting/corridorlamp/corridorlamp.mdl",
    "models/env/lighting/corridor_ceil_lamp/corridor_ceil_lamp.mdl",
    "models/env/lighting/dance_spots/dance_spots.mdl",
    "models/env/lighting/jelly_lamp/jellylamp.mdl",
    "models/env/lighting/lamp_trumpet/lamp_trumpet_tall.mdl",
    "models/esquire/esquire.mdl",
    "models/foodnhouseholditems/apple.mdl",
    "models/foodnhouseholditems/apple1.mdl",
    "models/foodnhouseholditems/apple2.mdl",
    "models/foodnhouseholditems/applejacks.mdl",
    "models/foodnhouseholditems/bacon.mdl",
    "models/foodnhouseholditems/baconcooked.mdl",
    "models/foodnhouseholditems/bacon_2.mdl",
    "models/foodnhouseholditems/bagel1.mdl",
    "models/foodnhouseholditems/bagel2.mdl",
    "models/foodnhouseholditems/bagel3.mdl",
    "models/foodnhouseholditems/bagette.mdl",
    "models/foodnhouseholditems/balloons.mdl",
    "models/foodnhouseholditems/balloonshappy.mdl",
    "models/foodnhouseholditems/bananna.mdl",
    "models/foodnhouseholditems/bananna_bunch.mdl",
    "models/foodnhouseholditems/beercan01.mdl",
    "models/foodnhouseholditems/beercan02.mdl",
    "models/foodnhouseholditems/beercan03.mdl",
    "models/foodnhouseholditems/beer_master.mdl",
    "models/foodnhouseholditems/beer_stoltz.mdl",
    "models/foodnhouseholditems/blox.mdl",
    "models/foodnhouseholditems/blox2.mdl",
    "models/foodnhouseholditems/bread-1.mdl",
    "models/foodnhouseholditems/bread-2.mdl",
    "models/foodnhouseholditems/bread-3.mdl",
    "models/foodnhouseholditems/bread-4.mdl",
    "models/foodnhouseholditems/bread_half.mdl",
    "models/foodnhouseholditems/bread_loaf.mdl",
    "models/foodnhouseholditems/bread_slice.mdl",
    "models/foodnhouseholditems/burgergtaiv.mdl",
    "models/foodnhouseholditems/burgergtasa.mdl",
    "models/foodnhouseholditems/burgersims2.mdl",
    "models/foodnhouseholditems/cabbage1.mdl",
    "models/foodnhouseholditems/cabbage2.mdl",
    "models/foodnhouseholditems/cabbage3.mdl",
    "models/foodnhouseholditems/cake.mdl",
    "models/foodnhouseholditems/cake1a.mdl",
    "models/foodnhouseholditems/cake1b.mdl",
    "models/foodnhouseholditems/cake2a.mdl",
    "models/foodnhouseholditems/cake2b.mdl",
    "models/foodnhouseholditems/cake3a.mdl",
    "models/foodnhouseholditems/cake3b.mdl",
    "models/foodnhouseholditems/cake4a.mdl",
    "models/foodnhouseholditems/cake4b.mdl",
    "models/foodnhouseholditems/cake5a.mdl",
    "models/foodnhouseholditems/cake5b.mdl",
    "models/foodnhouseholditems/cakepiece.mdl",
    "models/foodnhouseholditems/cakepiece2.mdl",
    "models/foodnhouseholditems/cakeplate.mdl",
    "models/foodnhouseholditems/cakeslice1.mdl",
    "models/foodnhouseholditems/cakeslice2.mdl",
    "models/foodnhouseholditems/cake_b.mdl",
    "models/foodnhouseholditems/carrot.mdl",
    "models/foodnhouseholditems/champagne.mdl",
    "models/foodnhouseholditems/champagne2.mdl",
    "models/foodnhouseholditems/champagne2b.mdl",
    "models/foodnhouseholditems/champagne3.mdl",
    "models/foodnhouseholditems/champagneonplate.mdl",
    "models/foodnhouseholditems/champagneplate.mdl",
    "models/foodnhouseholditems/champglass.mdl",
    "models/foodnhouseholditems/cheerios.mdl",
    "models/foodnhouseholditems/cheesewheel1a.mdl",
    "models/foodnhouseholditems/cheesewheel1b.mdl",
    "models/foodnhouseholditems/cheesewheel1c.mdl",
    "models/foodnhouseholditems/cheesewheel2a.mdl",
    "models/foodnhouseholditems/cheesewheel2b.mdl",
    "models/foodnhouseholditems/cheesewheel2c.mdl",
    "models/foodnhouseholditems/chicken_wrap.mdl",
    "models/foodnhouseholditems/chili.mdl",
    "models/foodnhouseholditems/chipsbag1.mdl",
    "models/foodnhouseholditems/chipsbag2.mdl",
    "models/foodnhouseholditems/chipsbag3.mdl",
    "models/foodnhouseholditems/chipscheezit.mdl",
    "models/foodnhouseholditems/chipsdoritos.mdl",
    "models/foodnhouseholditems/chipsdoritos2.mdl",
    "models/foodnhouseholditems/chipsdoritos3.mdl",
    "models/foodnhouseholditems/chipsdoritos4.mdl",
    "models/foodnhouseholditems/chipsdoritos5.mdl",
    "models/foodnhouseholditems/chipsdoritos6.mdl",
    "models/foodnhouseholditems/chipsfritos.mdl",
    "models/foodnhouseholditems/chipsfritosbbq.mdl",
    "models/foodnhouseholditems/chipsfritoshoops.mdl",
    "models/foodnhouseholditems/chipsfritostwists.mdl",
    "models/foodnhouseholditems/chipslays.mdl",
    "models/foodnhouseholditems/chipslays2.mdl",
    "models/foodnhouseholditems/chipslays3.mdl",
    "models/foodnhouseholditems/chipslays4.mdl",
    "models/foodnhouseholditems/chipslays5.mdl",
    "models/foodnhouseholditems/chipslays6.mdl",
    "models/foodnhouseholditems/chipslays7.mdl",
    "models/foodnhouseholditems/chipslays8.mdl",
    "models/foodnhouseholditems/chipstropical.mdl",
    "models/foodnhouseholditems/chipstwisties.mdl",
    "models/foodnhouseholditems/chocolatine.mdl",
    "models/foodnhouseholditems/chocorings.mdl",
    "models/foodnhouseholditems/cillitbang.mdl",
    "models/foodnhouseholditems/clorox.mdl",
    "models/foodnhouseholditems/coconut.mdl",
    "models/foodnhouseholditems/coconut_drink.mdl",
    "models/foodnhouseholditems/coconut_half.mdl",
    "models/foodnhouseholditems/coffee_nescafe.mdl",
    "models/foodnhouseholditems/cokopops.mdl",
    "models/foodnhouseholditems/cola.mdl",
    "models/foodnhouseholditems/colabig.mdl",
    "models/foodnhouseholditems/cola_swift1.mdl",
    "models/foodnhouseholditems/cola_swift2.mdl",
    "models/foodnhouseholditems/cookies.mdl",
    "models/foodnhouseholditems/corn.mdl",
    "models/foodnhouseholditems/croissant.mdl",
    "models/foodnhouseholditems/digestive.mdl",
    "models/foodnhouseholditems/digestive2.mdl",
    "models/foodnhouseholditems/donut.mdl",
    "models/foodnhouseholditems/egg.mdl",
    "models/foodnhouseholditems/egg1.mdl",
    "models/foodnhouseholditems/egg2.mdl",
    "models/foodnhouseholditems/eggplant.mdl",
    "models/foodnhouseholditems/egg_box1.mdl",
    "models/foodnhouseholditems/egg_box2.mdl",
    "models/foodnhouseholditems/egg_box3.mdl",
    "models/foodnhouseholditems/egg_box4.mdl",
    "models/foodnhouseholditems/fishbass.mdl",
    "models/foodnhouseholditems/fishcatfish.mdl",
    "models/foodnhouseholditems/fishgolden.mdl",
    "models/foodnhouseholditems/fishrainbow.mdl",
    "models/foodnhouseholditems/fishsteak.mdl",
    "models/foodnhouseholditems/gourd.mdl",
    "models/foodnhouseholditems/grapes1.mdl",
    "models/foodnhouseholditems/grapes2.mdl",
    "models/foodnhouseholditems/grapes3.mdl",
    "models/foodnhouseholditems/honey_jar.mdl",
    "models/foodnhouseholditems/hotdog.mdl",
    "models/foodnhouseholditems/icecream.mdl",
    "models/foodnhouseholditems/icecream1.mdl",
    "models/foodnhouseholditems/icecream2.mdl",
    "models/foodnhouseholditems/icecream3.mdl",
    "models/foodnhouseholditems/icecream4.mdl",
    "models/foodnhouseholditems/icecream5.mdl",
    "models/foodnhouseholditems/icecream6.mdl",
    "models/foodnhouseholditems/icecream_empty1.mdl",
    "models/foodnhouseholditems/icecream_empty2.mdl",
    "models/foodnhouseholditems/icecream_empty3.mdl",
    "models/foodnhouseholditems/icecream_empty4.mdl",
    "models/foodnhouseholditems/icecream_empty5.mdl",
    "models/foodnhouseholditems/icecream_empty6.mdl",
    "models/foodnhouseholditems/icecream_lid1.mdl",
    "models/foodnhouseholditems/icecream_lid2.mdl",
    "models/foodnhouseholditems/icecream_lid3.mdl",
    "models/foodnhouseholditems/icecream_lid4.mdl",
    "models/foodnhouseholditems/icecream_lid5.mdl",
    "models/foodnhouseholditems/icecream_lid6.mdl",
    "models/foodnhouseholditems/icecream_open1.mdl",
    "models/foodnhouseholditems/icecream_open2.mdl",
    "models/foodnhouseholditems/icecream_open3.mdl",
    "models/foodnhouseholditems/icecream_open4.mdl",
    "models/foodnhouseholditems/icecream_open5.mdl",
    "models/foodnhouseholditems/icecream_open6.mdl",
    "models/foodnhouseholditems/juice.mdl",
    "models/foodnhouseholditems/juice2.mdl",
    "models/foodnhouseholditems/juice3.mdl",
    "models/foodnhouseholditems/juice4.mdl",
    "models/foodnhouseholditems/juicesmall.mdl",
    "models/foodnhouseholditems/kellogscornflakes.mdl",
    "models/foodnhouseholditems/ketchup.mdl",
    "models/foodnhouseholditems/kinderbox.mdl",
    "models/foodnhouseholditems/kinderboxempty.mdl",
    "models/foodnhouseholditems/kinderboxopen.mdl",
    "models/foodnhouseholditems/kindersurprise.mdl",
    "models/foodnhouseholditems/kindersurprise2.mdl",
    "models/foodnhouseholditems/kindersurprisehalf.mdl",
    "models/foodnhouseholditems/leek.mdl",
    "models/foodnhouseholditems/lemoncleaner.mdl",
    "models/foodnhouseholditems/lettuce.mdl",
    "models/foodnhouseholditems/lobster.mdl",
    "models/foodnhouseholditems/lobster2.mdl",
    "models/foodnhouseholditems/marabou1.mdl",
    "models/foodnhouseholditems/marabou2.mdl",
    "models/foodnhouseholditems/marabou3.mdl",
    "models/foodnhouseholditems/marabou4.mdl",
    "models/foodnhouseholditems/mcdburger.mdl",
    "models/foodnhouseholditems/mcdburgerbox.mdl",
    "models/foodnhouseholditems/mcdburgerboxclosed.mdl",
    "models/foodnhouseholditems/mcdburgerboxempty.mdl",
    "models/foodnhouseholditems/mcddrink.mdl",
    "models/foodnhouseholditems/mcdfrenchfries.mdl",
    "models/foodnhouseholditems/mcdfrenchfriesempty.mdl",
    "models/foodnhouseholditems/mcdfrenchfry.mdl",
    "models/foodnhouseholditems/mcdfriedchickenleg.mdl",
    "models/foodnhouseholditems/mcdfriedchickenlegs.mdl",
    "models/foodnhouseholditems/mcdketchup.mdl",
    "models/foodnhouseholditems/mcdketchup2.mdl",
    "models/foodnhouseholditems/mcdmeal.mdl",
    "models/foodnhouseholditems/mcdmeal2.mdl",
    "models/foodnhouseholditems/mcdmealplate.mdl",
    "models/foodnhouseholditems/meat3.mdl",
    "models/foodnhouseholditems/meat4.mdl",
    "models/foodnhouseholditems/meat5.mdl",
    "models/foodnhouseholditems/meat6.mdl",
    "models/foodnhouseholditems/meat7.mdl",
    "models/foodnhouseholditems/meat8.mdl",
    "models/foodnhouseholditems/meat9.mdl",
    "models/foodnhouseholditems/meat9b.mdl",
    "models/foodnhouseholditems/meat_ribs.mdl",
    "models/foodnhouseholditems/milk.mdl",
    "models/foodnhouseholditems/milk2.mdl",
    "models/foodnhouseholditems/miniwheats.mdl",
    "models/foodnhouseholditems/newspaper1.mdl",
    "models/foodnhouseholditems/newspaper2.mdl",
    "models/foodnhouseholditems/nutella.mdl",
    "models/foodnhouseholditems/orange.mdl",
    "models/foodnhouseholditems/pancake.mdl",
    "models/foodnhouseholditems/pancakes.mdl",
    "models/foodnhouseholditems/pandapuffs.mdl",
    "models/foodnhouseholditems/paperbag1.mdl",
    "models/foodnhouseholditems/paperbag2.mdl",
    "models/foodnhouseholditems/paperbag3.mdl",
    "models/foodnhouseholditems/paperbag4.mdl",
    "models/foodnhouseholditems/paperbag5.mdl",
    "models/foodnhouseholditems/peanut_butter.mdl",
    "models/foodnhouseholditems/pear.mdl",
    "models/foodnhouseholditems/pepper1.mdl",
    "models/foodnhouseholditems/pepper2.mdl",
    "models/foodnhouseholditems/pepper3.mdl",
    "models/foodnhouseholditems/picklejar.mdl",
    "models/foodnhouseholditems/pie.mdl",
    "models/foodnhouseholditems/pineapple.mdl",
    "models/foodnhouseholditems/pineapple_drink.mdl",
    "models/foodnhouseholditems/piranha.mdl",
    "models/foodnhouseholditems/pizza.mdl",
    "models/foodnhouseholditems/pizzab.mdl",
    "models/foodnhouseholditems/pizzabox.mdl",
    "models/foodnhouseholditems/pizzaboxbottom.mdl",
    "models/foodnhouseholditems/pizzaboxtop.mdl",
    "models/foodnhouseholditems/pizzaslice.mdl",
    "models/foodnhouseholditems/pizzaslicehalf.mdl",
    "models/foodnhouseholditems/plate.mdl",
    "models/foodnhouseholditems/potato.mdl",
    "models/foodnhouseholditems/pretzel.mdl",
    "models/foodnhouseholditems/pumpkin01.mdl",
    "models/foodnhouseholditems/salmon.mdl",
    "models/foodnhouseholditems/sandwich.mdl",
    "models/foodnhouseholditems/servingplate.mdl",
    "models/foodnhouseholditems/soapfud.mdl",
    "models/foodnhouseholditems/soapjizz.mdl",
    "models/foodnhouseholditems/sodacan01.mdl",
    "models/foodnhouseholditems/sodacan02.mdl",
    "models/foodnhouseholditems/sodacan03.mdl",
    "models/foodnhouseholditems/sodacan04.mdl",
    "models/foodnhouseholditems/sodacan05.mdl",
    "models/foodnhouseholditems/sodacan06.mdl",
    "models/foodnhouseholditems/sodacanb01.mdl",
    "models/foodnhouseholditems/sodacanb02.mdl",
    "models/foodnhouseholditems/sodacanb03.mdl",
    "models/foodnhouseholditems/sodacanb04.mdl",
    "models/foodnhouseholditems/sodacanc01.mdl",
    "models/foodnhouseholditems/softener1.mdl",
    "models/foodnhouseholditems/softener2.mdl",
    "models/foodnhouseholditems/softener3.mdl",
    "models/foodnhouseholditems/softener4.mdl",
    "models/foodnhouseholditems/sprunk1.mdl",
    "models/foodnhouseholditems/sprunk2.mdl",
    "models/foodnhouseholditems/steak1.mdl",
    "models/foodnhouseholditems/steak2.mdl",
    "models/foodnhouseholditems/sweetroll.mdl",
    "models/foodnhouseholditems/toast.mdl",
    "models/foodnhouseholditems/toblerone.mdl",
    "models/foodnhouseholditems/toffifee.mdl",
    "models/foodnhouseholditems/toiletpaper1.mdl",
    "models/foodnhouseholditems/toiletpaper2.mdl",
    "models/foodnhouseholditems/tomato.mdl",
    "models/foodnhouseholditems/trolley.mdl",
    "models/foodnhouseholditems/trolley2.mdl",
    "models/foodnhouseholditems/turkey.mdl",
    "models/foodnhouseholditems/turkey2.mdl",
    "models/foodnhouseholditems/turkeyleg.mdl",
    "models/foodnhouseholditems/watermelon_half.mdl",
    "models/foodnhouseholditems/watermelon_slice.mdl",
    "models/foodnhouseholditems/watermelon_unbreakable.mdl",
    "models/foodnhouseholditems/windowcleaner.mdl",
    "models/foodnhouseholditems/winebottle1.mdl",
    "models/foodnhouseholditems/winebottle2.mdl",
    "models/foodnhouseholditems/winebottle3.mdl",
    "models/foodnhouseholditems/winebottle4.mdl",
    "models/foodnhouseholditems/wine_red1.mdl",
    "models/foodnhouseholditems/wine_red2.mdl",
    "models/foodnhouseholditems/wine_red3.mdl",
    "models/foodnhouseholditems/wine_rose1.mdl",
    "models/foodnhouseholditems/wine_rose2.mdl",
    "models/foodnhouseholditems/wine_white1.mdl",
    "models/foodnhouseholditems/wine_white2.mdl",
    "models/foodnhouseholditems/wine_white3.mdl",
    "models/francis115/donotenter.mdl",
    "models/francis115/speed.mdl",
    "models/francis115/stop_sign.mdl",
    "models/freeman/air_canister.mdl",
    "models/freeman/atari2600.mdl",
    "models/freeman/atari2600_controller.mdl",
    "models/freeman/bouncycastle.mdl",
    "models/freeman/chair_folding.mdl",
    "models/freeman/chair_lounger.mdl",
    "models/freeman/cookie.mdl",
    "models/freeman/fin.mdl",
    "models/freeman/finhat.mdl",
    "models/freeman/flexcuffs.mdl",
    "models/freeman/guncase.mdl",
    "models/freeman/harpoon.mdl",
    "models/freeman/harpoongun.mdl",
    "models/freeman/laaaaw.mdl",
    "models/freeman/microphone_alone.mdl",
    "models/freeman/microphone_full.mdl",
    "models/freeman/microphone_stand.mdl",
    "models/freeman/old_tv.mdl",
    "models/freeman/policebadge.mdl",
    "models/freeman/ponyslaystation_4.mdl",
    "models/freeman/ps4_eyething.mdl",
    "models/freeman/pudding.mdl",
    "models/freeman/putter.mdl",
    "models/freeman/speaker_standing.mdl",
    "models/freeman/speedbump.mdl",
    "models/freeman/xbone.mdl",
    "models/freeman/xbone_kinect.mdl",
    "models/freeman/zippo.mdl",
    "models/freeman/3ds/3ds.mdl",
    "models/freeman/bag/bag.mdl",
    "models/freeman/custom/props/training_facility/chicago.mdl",
    "models/freeman/custom/props/training_facility/goblet.mdl",
    "models/freeman/custom/props/training_facility/vhs.mdl",
    "models/freeman/dummies/dummies.mdl",
    "models/freeman/ewwcooties/unlesstheybringmoreplanks.mdl",
    "models/freeman/floppy/floppy.mdl",
    "models/freeman/gba/gba.mdl",
    "models/freeman/geetar/geetar.mdl",
    "models/freeman/grapplinghook/scripthook.mdl",
    "models/freeman/imac/imac.mdl",
    "models/freeman/ipad/ipad.mdl",
    "models/freeman/ipod/ipod.mdl",
    "models/freeman/jailbroken/jailbroken.mdl",
    "models/freeman/kinect/kinect.mdl",
    "models/freeman/lackintosh/lackintosh.mdl",
    "models/freeman/maverick/maverick.mdl",
    "models/freeman/n64/n64.mdl",
    "models/freeman/onahorse/onahorse.mdl",
    "models/freeman/pickaxe/pickaxe.mdl",
    "models/freeman/ponyslaystation/ponyslaystation.mdl",
    "models/freeman/ponyslaystation/psvita.mdl",
    "models/freeman/rubiks/rubiks.mdl",
    "models/freeman/swagberg/swagberg.mdl",
    "models/freeman/toothbrush/toothbrush.mdl",
    "models/freeman/topcat/topcat.mdl",
    "models/freeman/toshare/toshare.mdl",
    "models/freeman/wheatleys/wheatleys.mdl",
    "models/freeman/worththeweight/worththeweight.mdl",
    "models/freeman/xbro/xbro.mdl",
    "models/freeman/xperia/xperia.mdl",
    "models/furniturepack2/basicdesk.mdl",
    "models/furniturepack2/basicdesk2.mdl",
    "models/furniturepack2/basicdesk3.mdl",
    "models/furniturepack2/bedroombed1.mdl",
    "models/furniturepack2/bedroombed2.mdl",
    "models/furniturepack2/bedroomdrawers.mdl",
    "models/furniturepack2/bedroomtalldrawers.mdl",
    "models/furniturepack2/bedroomtwinframe.mdl",
    "models/furniturepack2/bedroomtwinframecomplete1.mdl",
    "models/furniturepack2/bedroomtwinframecomplete2.mdl",
    "models/furniturepack2/bigtvstand.mdl",
    "models/furniturepack2/coffeetable.mdl",
    "models/furniturepack2/cornerdesk1.mdl",
    "models/furniturepack2/cornerdesk2.mdl",
    "models/furniturepack2/couch1.mdl",
    "models/furniturepack2/couch1_2.mdl",
    "models/furniturepack2/couchtable.mdl",
    "models/furniturepack2/desksec.mdl",
    "models/furniturepack2/desksec2.mdl",
    "models/furniturepack2/desksecglass.mdl",
    "models/furniturepack2/desksecglass2.mdl",
    "models/furniturepack2/dishwasher.mdl",
    "models/furniturepack2/fridge.mdl",
    "models/furniturepack2/kitchencounter.mdl",
    "models/furniturepack2/kitchencounterisland.mdl",
    "models/furniturepack2/kitchencounterislandsec.mdl",
    "models/furniturepack2/kitchencounterislandsec2.mdl",
    "models/furniturepack2/kitchencounterislandsecout.mdl",
    "models/furniturepack2/kitchencountersec.mdl",
    "models/furniturepack2/kitchencountersink.mdl",
    "models/furniturepack2/kitchencountersinkwater.mdl",
    "models/furniturepack2/kitchencountertopcab.mdl",
    "models/furniturepack2/kitchencountertopcab2.mdl",
    "models/furniturepack2/kitchencountertopcab3.mdl",
    "models/furniturepack2/kitchencountertopcabsec.mdl",
    "models/furniturepack2/kitchentable.mdl",
    "models/furniturepack2/kitchentable1.mdl",
    "models/furniturepack2/kitchentable2.mdl",
    "models/furniturepack2/kitchentablechair1.mdl",
    "models/furniturepack2/kitchentablechair2.mdl",
    "models/furniturepack2/kitchentablechair3.mdl",
    "models/furniturepack2/shower.mdl",
    "models/furniturepack2/smlcouch1.mdl",
    "models/furniturepack2/stove.mdl",
    "models/furniturepack2/trashcan.mdl",
    "models/furniturepack2/tvstand.mdl",
    "models/gentleman/gentleman.mdl",
    "models/gmod_tower/suitetv.mdl",
    "models/gm_forest/tree_alder.mdl",
    "models/green swizzle/green swizzle.mdl",
    "models/highrise/cubicle_monitor_01.mdl",
    "models/highrise/lobby_chair_01.mdl",
    "models/highrise/lobby_chair_02.mdl",
    "models/highrise/potted_plant_05.mdl",
    "models/highrise/sconce_01.mdl",
    "models/highrise/tall_lamp_01.mdl",
    "models/highrise/trashcanashtray_01.mdl",
    "models/highrise/trash_can_03.mdl",
    "models/irish coffee/irish coffee.mdl",
    "models/jarate toddy/jarate toddy.mdl",
    "models/manhattan/manhattan.mdl",
    "models/margarita/margarita.mdl",
    "models/martini/martini.mdl",
    "models/maxib123/pooltable.mdl",
    "models/mimosa/mimosa.mdl",
    "models/pg_props/pg_hospital/pg_ekg.mdl",
    "models/pg_props/pg_hospital/pg_oplight.mdl",
    "models/pg_props/pg_hospital/pg_optable.mdl",
    "models/pg_props/pg_hospital/pg_roll_table.mdl",
    "models/props/de_inferno/bench_concrete.mdl",
    "models/props/de_inferno/fountain.mdl",
    "models/props/de_inferno/lattice.mdl",
    "models/props/de_piranesi/pi_bench.mdl",
    "models/props/de_piranesi/pi_sundial.mdl",
    "models/props/de_tides/patio_chair2.mdl",
    "models/props/de_tides/patio_table2.mdl",
    "models/props/de_tides/planter.mdl",
    "models/props_downtown/bar_long.mdl",
    "models/props_downtown/bar_long_endcorner.mdl",
    "models/props_downtown/bed_motel01.mdl",
    "models/props_downtown/booth01.mdl",
    "models/props_downtown/booth02.mdl",
    "models/props_downtown/booth_table.mdl",
    "models/props_downtown/pooltable.mdl",
    "models/props_downtown/sign_donotenter.mdl",
    "models/props_equipment/fountain_drinks.mdl",
    "models/props_equipment/phone_booth.mdl",
    "models/props_equipment/security_desk1.mdl",
    "models/props_equipment/sleeping_bag1.mdl",
    "models/props_equipment/sleeping_bag2.mdl",
    "models/props_equipment/surgicaltray_01.mdl",
    "models/props_fortifications/barricade_razorwire001_128_reference.mdl",
    "models/props_fortifications/concrete_barrier001_128_reference.mdl",
    "models/props_fortifications/concrete_barrier001_96_reference.mdl",
    "models/props_fortifications/concrete_block001_128_reference.mdl",
    "models/props_fortifications/concrete_wall001_140_reference.mdl",
    "models/props_fortifications/concrete_wall001_96_reference.mdl",
    "models/props_fortifications/orange_cone001_reference.mdl",
    "models/props_fortifications/police_barrier001_128_reference.mdl",
    "models/props_fortifications/traffic_barrier001.mdl",
    "models/props_furniture/cafe_barstool1.mdl",
    "models/props_furniture/piano.mdl",
    "models/props_furniture/piano_bench.mdl",
    "models/props_furniture/picture_frame8.mdl",
    "models/props_interiors/bathtub01.mdl",
    "models/props_interiors/bed_motel.mdl",
    "models/props_interiors/cashregister01.mdl",
    "models/props_interiors/chair01.mdl",
    "models/props_interiors/chairlobby01.mdl",
    "models/props_interiors/chairs_airport.mdl",
    "models/props_interiors/chair_cafeteria.mdl",
    "models/props_interiors/coffee_maker.mdl",
    "models/props_interiors/copymachine01.mdl",
    "models/props_interiors/corkboardverticle01.mdl",
    "models/props_interiors/desk_executive.mdl",
    "models/props_interiors/desk_motel.mdl",
    "models/props_interiors/dining_table_round.mdl",
    "models/props_interiors/dinning_table_oval.mdl",
    "models/props_interiors/lamp_table02.mdl",
    "models/props_interiors/magazine_rack.mdl",
    "models/props_interiors/medicalcabinet02.mdl",
    "models/props_interiors/ottoman01.mdl",
    "models/props_interiors/painting_landscape01.mdl",
    "models/props_interiors/painting_portrait01.mdl",
    "models/props_interiors/paper_tray.mdl",
    "models/props_interiors/patio_chair2_white.mdl",
    "models/props_interiors/printer.mdl",
    "models/props_interiors/refrigerator03.mdl",
    "models/props_interiors/shelvinggrocery01.mdl",
    "models/props_interiors/shelvingstore01.mdl",
    "models/props_interiors/side_table_square.mdl",
    "models/props_interiors/sink_kitchen.mdl",
    "models/props_interiors/soap_dispenser.mdl",
    "models/props_interiors/sofa01.mdl",
    "models/props_interiors/sofa02.mdl",
    "models/props_interiors/sofa_chair02.mdl",
    "models/props_interiors/table_cafeteria.mdl",
    "models/props_interiors/table_picnic.mdl",
    "models/props_interiors/toiletpaperdispenser_residential.mdl",
    "models/props_interiors/toiletpaperroll.mdl",
    "models/props_interiors/trashcan01.mdl",
    "models/props_interiors/trashcankitchen01.mdl",
    "models/props_interiors/water_cooler.mdl",
    "models/props_junk/trashcluster01a_corner.mdl",
    "models/props_office/desk_01.mdl",
    "models/props_office/file_cabinet_03.mdl",
    "models/props_plants/plantairport01.mdl",
    "models/props_street/awning_department_store.mdl",
    "models/props_unique/firepit_campground.mdl",
    "models/props_unique/wheelchair01.mdl",
    "models/props_unique/hospital/exam_table.mdl",
    "models/props_unique/hospital/gurney.mdl",
    "models/props_unique/hospital/hospital_bed.mdl",
    "models/props_unique/hospital/iv_pole.mdl",
    "models/props_unique/hospital/surgery_lamp.mdl",
    "models/props_unique/spawn_apartment/coffeeammo.mdl",
    "models/props_unique/spawn_apartment/lantern.mdl",
    "models/props_urban/bench001.mdl",
    "models/props_urban/hotel_curtain001.mdl",
    "models/props_urban/light_fixture01.mdl",
    "models/props_urban/outhouse001.mdl",
    "models/props_urban/plastic_chair001.mdl",
    "models/props_vehicles/ambulance.mdl",
    "models/props_vtmb/armchair.mdl",
    "models/props_vtmb/bedmodern.mdl",
    "models/props_vtmb/cage.mdl",
    "models/props_vtmb/camcorder.mdl",
    "models/props_vtmb/cash_register.mdl",
    "models/props_vtmb/cdcase.mdl",
    "models/props_vtmb/chairfancyhotel.mdl",
    "models/props_vtmb/chair_modern.mdl",
    "models/props_vtmb/changedish.mdl",
    "models/props_vtmb/chinacabinet.mdl",
    "models/props_vtmb/computer.mdl",
    "models/props_vtmb/couch_vic.mdl",
    "models/props_vtmb/dayplanner.mdl",
    "models/props_vtmb/dayplanner_closed.mdl",
    "models/props_vtmb/desk_executive.mdl",
    "models/props_vtmb/druglab.mdl",
    "models/props_vtmb/fancybed.mdl",
    "models/props_vtmb/fancy_phone.mdl",
    "models/props_vtmb/feather_duster.mdl",
    "models/props_vtmb/grandpiano.mdl",
    "models/props_vtmb/grandpiano_stool.mdl",
    "models/props_vtmb/heartbed.mdl",
    "models/props_vtmb/hotelchair.mdl",
    "models/props_vtmb/massagetable.mdl",
    "models/props_vtmb/padlock1.mdl",
    "models/props_vtmb/safe.mdl",
    "models/props_vtmb/soap.mdl",
    "models/props_vtmb/sofa.mdl",
    "models/props_vtmb/stapler.mdl",
    "models/props_vtmb/steel_desk.mdl",
    "models/props_vtmb/table_dining.mdl",
    "models/props_vtmb/taperecorder.mdl",
    "models/props_vtmb/toothbrush.mdl",
    "models/props_vtmb/turntable.mdl",
    "models/props_vtmb/wallet.mdl",
    "models/props_warehouse/office_furniture_coffee_table.mdl",
    "models/props_warehouse/office_furniture_couch.mdl",
    "models/props_warehouse/office_furniture_desk.mdl",
    "models/props_warehouse/office_furniture_desk_corner.mdl",
    "models/props_warehouse/table_01.mdl",
    "models/props_warehouse/toolbox.mdl",
    "models/props_waterfront/awning01.mdl",
    "models/raspberry fields/raspberry fields.mdl",
    "models/sal/camera/camera_bottom.mdl",
    "models/sal/camera/camera_full.mdl",
    "models/sal/camera/camera_top.mdl",
    "models/sal/office/binder2.mdl",
    "models/sal/office/chair1.mdl",
    "models/sal/office/chair2.mdl",
    "models/sal/office/conftable3.mdl",
    "models/sal/office/flag.mdl",
    "models/sal/office/keyboard.mdl",
    "models/sal/office/lazychair.mdl",
    "models/sal/office/monitor.mdl",
    "models/sal/office/mouse.mdl",
    "models/sal/office/officechair5_2.mdl",
    "models/sal/office/officedesk.mdl",
    "models/sal/office/officedesk_clean4.mdl",
    "models/sal/office/officeshelf.mdl",
    "models/sal/office/organizer.mdl",
    "models/sal/office/pencup.mdl",
    "models/sano grog/sano grog.mdl",
    "models/scenery/furniture/coffeetable1/vestbl.mdl",
    "models/scenery/structural/vesuvius/bartap.mdl",
    "models/sickness/bk_booth2.mdl",
    "models/sickness/cashregister_pos.mdl",
    "models/sickness/checkout_01.mdl",
    "models/sickness/checkout_display_01.mdl",
    "models/sickness/dairyfreezer_01.mdl",
    "models/sickness/diamondsign_01.mdl",
    "models/sickness/diamondsign_02.mdl",
    "models/sickness/fridge_01.mdl",
    "models/sickness/hussman_01.mdl",
    "models/sickness/hussman_02.mdl",
    "models/sickness/parkingmeter_01.mdl",
    "models/sickness/producecooler_01.mdl",
    "models/sickness/shelfbase_01.mdl",
    "models/sickness/shelf_01.mdl",
    "models/sickness/splitway_02.mdl",
    "models/sickness/stove_01.mdl",
    "models/sickness/streetnamesign.mdl",
    "models/sickness/streetnamesign2.mdl",
    "models/sidecar/sidecar.mdl",
    "models/splayn/chair_gewerbe.mdl",
    "models/splayn/table_gewerbe.mdl",
    "models/splayn/rp/phone_old.mdl",
    "models/splayn/rp/ac/vase.mdl",
    "models/splayn/rp/lr/chair.mdl",
    "models/splayn/rp/lr/couch.mdl",
    "models/splayn/rp/lr/endtable1.mdl",
    "models/splayn/rp/lr/entertainment_c1.mdl",
    "models/splayn/rp/lr/lamp_small.mdl",
    "models/splayn/rp/lr/lamp_tall.mdl",
    "models/splayn/rp/of/desk1.mdl",
    "models/testmodels/apple_display.mdl",
    "models/testmodels/coffee_table_long.mdl",
    "models/testmodels/macbook_pro.mdl",
    "models/testmodels/sofa_double.mdl",
    "models/testmodels/sofa_single.mdl",
    "models/trees/pi_tree1.mdl",
    "models/trees/pi_tree3.mdl",
    "models/trees/pi_tree4.mdl",
    "models/trees/pi_tree5.mdl",
    "models/u4lab/chair_office_a.mdl",
    "models/u4lab/desk_office_a.mdl",
    "models/u4lab/track_lighting_a.mdl",
    "models/u4lab/tv_monitor_plasma.mdl",
    "models/unconid/pc_models/monitors/lcd_acer_16x9.mdl",
    "models/unconid/pc_models/monitors/lcd_lg_4x3.mdl",
    "models/unconid/pc_models/monitors/lcd_super_ultrawide.mdl",
    "models/unconid/pc_models/monitors/lcd_ultrawide_curved.mdl",
    "models/unconid/pc_models/monitors/lcd_ultrawide_nc.mdl",
    "models/wilderness/lamp6.mdl"
    
    
        }
    },
    ["Props de base"] = {
        icon = "games/16/garrysmod.png",
        props = {
            "models/Cranes/crane_frame.mdl",
"models/props_borealis/mooring_cleat01.mdl",
"models/props_borealis/door_wheel001a.mdl",
"models/props_borealis/borealis_door001a.mdl",
"models/props_borealis/bluebarrel001.mdl",
"models/props_c17/canister01a.mdl",
"models/props_c17/canister02a.mdl",
"models/props_c17/oildrum001_explosive.mdl",
"models/props_c17/oildrum001.mdl",
"models/props_c17/canister_propane01a.mdl",
"models/props_c17/bench01a.mdl",
"models/props_c17/column02a.mdl",
"models/props_c17/concrete_barrier001a.mdl",
"models/props_c17/display_cooler01a.mdl",
"models/props_c17/fence01a.mdl",
"models/props_c17/fence01b.mdl",
"models/props_c17/fence02a.mdl",
"models/props_c17/fence02b.mdl",
"models/props_c17/fence03a.mdl",
"models/props_c17/fence04a.mdl",
"models/props_wasteland/interior_fence001g.mdl",
"models/props_wasteland/interior_fence002d.mdl",
"models/props_wasteland/interior_fence002e.mdl",
"models/props_building_details/Storefront_Template001a_Bars.mdl",
"models/props_interiors/ElevatorShaft_Door01a.mdl",
"models/props_wasteland/prison_celldoor001b.mdl",
"models/props_c17/gate_door01a.mdl",
"models/props_c17/gate_door02a.mdl",
"models/props_c17/door01_left.mdl",
"models/props_doors/door03_slotted_left.mdl",
"models/props_c17/door02_double.mdl",
"models/props_c17/fountain_01.mdl",
"models/props_c17/FurnitureBathtub001a.mdl",
"models/props_c17/FurnitureBoiler001a.mdl",
"models/props_c17/FurnitureBed001a.mdl",
"models/props_wasteland/prison_bedframe001b.mdl",
"models/props_c17/FurnitureMattress001a.mdl",
"models/props_c17/FurnitureMattress001a.mdl",
"models/props_c17/FurnitureCouch001a.mdl",
"models/props_c17/FurnitureCouch002a.mdl",
"models/props_c17/FurnitureCupboard001a.mdl",
"models/props_c17/FurnitureDrawer001a.mdl",
"models/props_c17/FurnitureDrawer001a_Chunk01.mdl",
"models/props_c17/FurnitureDrawer001a_Chunk02.mdl",
"models/props_c17/FurnitureDrawer001a_Chunk03.mdl",
"models/props_c17/FurnitureDrawer001a_Chunk05.mdl",
"models/props_c17/FurnitureDrawer001a_Chunk06.mdl",
"models/props_c17/FurnitureDrawer001a_Shard01.mdl",
"models/props_c17/FurnitureDrawer002a.mdl",
"models/props_c17/FurnitureTable001a.mdl",
"models/props_c17/FurnitureTable002a.mdl",
"models/props_c17/FurnitureTable003a.mdl",
"models/props_c17/FurnitureDrawer003a.mdl",
"models/props_c17/FurnitureDresser001a.mdl",
"models/props_interiors/Furniture_shelf01a.mdl",
"models/props_c17/shelfunit01a.mdl",
"models/props_interiors/Furniture_Desk01a.mdl",
"models/props_interiors/Furniture_Vanity01a.mdl",
"models/props_c17/FurnitureShelf001a.mdl",
"models/props_c17/FurnitureShelf001b.mdl",
"models/props_c17/FurnitureShelf002a.mdl",
"models/props_c17/FurnitureToilet001a.mdl",
"models/props_c17/FurnitureSink001a.mdl",
"models/props_c17/FurnitureWashingmachine001a.mdl",
"models/props_c17/FurnitureFridge001a.mdl",
"models/props_interiors/refrigerator01a.mdl",
"models/props_interiors/refrigeratorDoor01a.mdl",
"models/props_interiors/refrigeratorDoor02a.mdl",
"models/props_c17/FurnitureFireplace001a.mdl",
"models/props_c17/furnitureStove001a.mdl",
"models/props_interiors/BathTub01a.mdl",
"models/props_interiors/pot01a.mdl",
"models/props_interiors/pot02a.mdl",
"models/props_wasteland/prison_heater001a.mdl",
"models/props_interiors/Radiator01a.mdl",
"models/props_c17/FurnitureRadiator001a.mdl",
"models/props_c17/GasPipes006a.mdl",
"models/props_c17/gravestone001a.mdl",
"models/props_c17/gravestone002a.mdl",
"models/props_c17/gravestone003a.mdl",
"models/props_c17/gravestone004a.mdl",
"models/props_c17/gravestone_coffinpiece001a.mdl",
"models/props_c17/gravestone_coffinpiece002a.mdl",
"models/props_c17/gravestone_cross001a.mdl",
"models/props_c17/gravestone_cross001b.mdl",
"models/props_c17/gravestone_statue001a.mdl",
"models/props_junk/PlasticCrate01a.mdl",
"models/props_junk/PlasticCrate01a.mdl",
"models/props_junk/PlasticCrate01a.mdl",
"models/props_junk/PlasticCrate01a.mdl",
"models/props_junk/PlasticCrate01a.mdl",
"models/props_c17/lampShade001a.mdl",
"models/props_c17/metalladder002b.mdl",
"models/props_c17/metalladder001.mdl",
"models/props_c17/metalladder002.mdl",
"models/props_c17/metalladder003.mdl",
"models/props_c17/signpole001.mdl",
"models/props_c17/utilitypole01a.mdl",
"models/props_c17/utilitypole01b.mdl",
"models/props_c17/utilitypole01d.mdl",
"models/props_c17/utilitypole02b.mdl",
"models/props_c17/utilitypole03a.mdl",
"models/props_c17/pulleyhook01.mdl",
"models/props_canal/bridge_pillar02.mdl",
"models/props_canal/canal_bridge01.mdl",
"models/props_canal/canal_bridge02.mdl",
"models/props_canal/canal_bridge03a.mdl",
"models/props_canal/canal_bridge03b.mdl",
"models/props_canal/canal_bridge04.mdl",
"models/props_canal/canal_cap001.mdl",
"models/props_c17/TrapPropeller_Blade.mdl",
"models/props_citizen_tech/windmill_blade002a.mdl",
"models/props_citizen_tech/windmill_blade004a.mdl",
"models/props_combine/breenglobe.mdl",
"models/props_combine/combine_barricade_short02a.mdl",
"models/props_combine/combine_bridge_b.mdl",
"models/props_combine/combine_fence01a.mdl",
"models/props_combine/combine_fence01b.mdl",
"models/props_combine/combine_window001.mdl",
"models/props_combine/headcrabcannister01a.mdl",
"models/props_combine/weaponstripper.mdl",
"models/props_debris/metal_panel01a.mdl",
"models/props_debris/metal_panel02a.mdl",
"models/Combine_Helicopter/helicopter_bomb01.mdl",
"models/props_docks/dock01_cleat01a.mdl",
"models/props_docks/channelmarker_gib01.mdl",
"models/props_docks/channelmarker_gib02.mdl",
"models/props_docks/channelmarker_gib03.mdl",
"models/props_docks/channelmarker_gib04.mdl",
"models/props_docks/dock01_pole01a_128.mdl",
"models/props_docks/dock01_pole01a_256.mdl",
"models/props_docks/dock02_pole02a.mdl",
"models/props_docks/dock02_pole02a_256.mdl",
"models/props_docks/dock03_pole01a.mdl",
"models/props_docks/dock03_pole01a_256.mdl",
"models/props_foliage/tree_poplar_01.mdl",
"models/props_combine/breenchair.mdl",
"models/props_interiors/Furniture_chair01a.mdl",
"models/props_c17/FurnitureChair001a.mdl",
"models/props_c17/chair02a.mdl",
"models/props_interiors/Furniture_chair03a.mdl",
"models/props_wasteland/controlroom_chair001a.mdl",
"models/props_trainstation/BenchOutdoor01a.mdl",
"models/props_wasteland/cafeteria_bench001a.mdl",
"models/props_wasteland/cafeteria_table001a.mdl",
"models/props_trainstation/bench_indoor001a.mdl",
"models/props_interiors/Furniture_Couch01a.mdl",
"models/props_interiors/Furniture_Couch02a.mdl",
"models/props_interiors/Furniture_Lamp01a.mdl",
"models/props_c17/Lockers001a.mdl",
"models/props_wasteland/kitchen_fridge001a.mdl",
"models/props_interiors/SinkKitchen01a.mdl",
"models/props_interiors/VendingMachineSoda01a.mdl",
"models/props_interiors/VendingMachineSoda01a_door.mdl",
"models/props_junk/wood_crate001a.mdl",
"models/props_junk/wood_crate001a_damaged.mdl",
"models/props_junk/wood_crate002a.mdl",
"models/props_junk/cardboard_box001a.mdl",
"models/props_junk/cardboard_box001a_gib01.mdl",
"models/props_junk/cardboard_box001b.mdl",
"models/props_junk/cardboard_box002a.mdl",
"models/props_junk/cardboard_box002a_gib01.mdl",
"models/props_junk/cardboard_box002b.mdl",
"models/props_junk/cardboard_box003a.mdl",
"models/props_junk/cardboard_box003a_gib01.mdl",
"models/props_junk/cardboard_box003b.mdl",
"models/props_junk/cardboard_box003b_gib01.mdl",
"models/props_junk/cardboard_box004a.mdl",
"models/props_junk/cardboard_box004a_gib01.mdl",
"models/props_junk/CinderBlock01a.mdl",
"models/props_junk/sawblade001a.mdl",
"models/props_junk/harpoon002a.mdl",
"models/props_junk/iBeam01a_cluster01.mdl",
"models/props_junk/iBeam01a.mdl",
"models/props_junk/meathook001a.mdl",
"models/props_junk/metal_paintcan001a.mdl",
"models/props_junk/MetalBucket01a.mdl",
"models/props_junk/MetalBucket02a.mdl",
"models/props_junk/gascan001a.mdl",
"models/props_junk/metalgascan.mdl",
"models/props_junk/plasticbucket001a.mdl",
"models/props_junk/PopCan01a.mdl",
"models/props_junk/propane_tank001a.mdl",
"models/props_junk/PropaneCanister001a.mdl",
"models/props_junk/PushCart01a.mdl",
"models/props_junk/ravenholmsign.mdl",
"models/props_junk/TrashBin01a.mdl",
"models/props_junk/TrafficCone001a.mdl",
"models/props_junk/TrashDumpster02b.mdl",
"models/props_junk/TrashDumpster01a.mdl",
"models/props_junk/TrashDumpster02.mdl",
"models/props_junk/wood_pallet001a.mdl",
"models/props_lab/blastdoor001a.mdl",
"models/props_lab/blastdoor001b.mdl",
"models/props_lab/blastdoor001c.mdl",
"models/props_lab/kennel_physics.mdl",
"models/props_lab/lockerdoorleft.mdl",
"models/props_lab/filecabinet02.mdl",
"models/props_wasteland/controlroom_filecabinet001a.mdl",
"models/props_wasteland/controlroom_filecabinet002a.mdl",
"models/props_wasteland/controlroom_storagecloset001a.mdl",
"models/props_wasteland/controlroom_storagecloset001b.mdl",
"models/props_wasteland/coolingtank02.mdl",
"models/props_wasteland/cranemagnet01a.mdl",
"models/props_wasteland/dockplank01b.mdl",
"models/props_wasteland/gaspump001a.mdl",
"models/props_wasteland/horizontalcoolingtank04.mdl",
"models/props_wasteland/kitchen_shelf002a.mdl",
"models/props_wasteland/kitchen_shelf001a.mdl",
"models/props_combine/breendesk.mdl",
"models/props_wasteland/controlroom_desk001a.mdl",
"models/props_wasteland/controlroom_desk001b.mdl",
"models/props_wasteland/kitchen_counter001c.mdl",
"models/props_wasteland/kitchen_counter001a.mdl",
"models/props_wasteland/kitchen_counter001b.mdl",
"models/props_wasteland/kitchen_counter001d.mdl",
"models/props_wasteland/kitchen_stove001a.mdl",
"models/props_wasteland/kitchen_stove002a.mdl",
"models/props_wasteland/laundry_basket001.mdl",
"models/props_wasteland/laundry_cart001.mdl",
"models/props_wasteland/laundry_cart002.mdl",
"models/props_wasteland/laundry_dryer001.mdl",
"models/props_wasteland/laundry_dryer002.mdl",
"models/props_wasteland/laundry_washer001a.mdl",
"models/props_wasteland/laundry_washer003.mdl",
"models/props_wasteland/light_spotlight01_lamp.mdl",
"models/props_wasteland/prison_lamp001c.mdl",
"models/props_wasteland/medbridge_base01.mdl",
"models/props_wasteland/medbridge_post01.mdl",
"models/props_wasteland/medbridge_strut01.mdl",
"models/props_wasteland/panel_leverHandle001a.mdl",
"models/props_wasteland/prison_shelf002a.mdl",
"models/props_c17/pulleywheels_small01.mdl",
"models/props_c17/pulleywheels_large01.mdl",
"models/props_wasteland/wheel01.mdl",
"models/props_wasteland/wheel01a.mdl",
"models/props_wasteland/wheel02a.mdl",
"models/props_wasteland/wheel02b.mdl",
"models/props_wasteland/wheel03a.mdl",
"models/props_wasteland/wheel03b.mdl",
"models/props_wasteland/wood_fence01a.mdl",
"models/props_wasteland/wood_fence02a.mdl",
"models/Gibs/HGIBS.mdl",
"models/Gibs/HGIBS_rib.mdl",
"models/Gibs/HGIBS_scapula.mdl",
"models/Gibs/HGIBS_spine.mdl",
"models/Gibs/Strider_Weapon.mdl",
"models/Gibs/Fast_Zombie_Legs.mdl",
"models/Gibs/Fast_Zombie_Torso.mdl",
"models/Gibs/Antlion_gib_Large_2.mdl",
"models/Gibs/helicopter_brokenpiece_01.mdl",
"models/Gibs/helicopter_brokenpiece_02.mdl",
"models/Gibs/helicopter_brokenpiece_03.mdl",
"models/Gibs/helicopter_brokenpiece_04_cockpit.mdl",
"models/Gibs/helicopter_brokenpiece_05_tailfan.mdl",
"models/Gibs/helicopter_brokenpiece_06_body.mdl",
"models/Gibs/wood_gib01a.mdl",
"models/Gibs/wood_gib01b.mdl",
"models/Gibs/wood_gib01c.mdl",
"models/Gibs/wood_gib01d.mdl",
"models/Gibs/wood_gib01e.mdl",
"models/props_c17/bench01a.mdl",
"models/props_c17/cashregister01a.mdl",
"models/props_c17/chair_kleiner03a.mdl",
"models/props_c17/chair_stool01a.mdl",
"models/props_c17/chair_office01a.mdl",
"models/props_c17/clock01.mdl",
"models/props_c17/doll01.mdl",
"models/props_c17/Frame002a.mdl",
"models/props_c17/gravestone001a.mdl",
"models/props_c17/gravestone002a.mdl",
"models/props_c17/gravestone003a.mdl",
"models/props_c17/gravestone004a.mdl",
"models/props_c17/FurnitureWashingmachine001a.mdl",
"models/props_c17/FurnitureToilet001a.mdl",
"models/props_c17/FurnitureSink001a.mdl",
"models/props_c17/lamp001a.mdl",
"models/props_c17/metalPot001a.mdl",
"models/props_c17/metalPot002a.mdl",
"models/props_interiors/pot02a.mdl",
"models/props_interiors/pot01a.mdl",
"models/props_lab/Cleaver.mdl",
"models/props_lab/Ladel.mdl",
"models/props_c17/playground_carousel01.mdl",
"models/props_c17/playground_jungle_gym01a.mdl",
"models/props_c17/playground_jungle_gym01b.mdl",
"models/props_c17/playground_swingset01.mdl",
"models/props_c17/playground_swingset_seat01a.mdl",
"models/props_c17/playground_teetertoter_seat.mdl",
"models/props_c17/playground_teetertoter_stan.mdl",
"models/props_c17/playgroundslide01.mdl",
"models/props_c17/playgroundTick-tack-toe_block01a.mdl",
"models/props_c17/playgroundTick-tack-toe_post01.mdl",
"models/props_c17/statue_horse.mdl",
"models/props_c17/streetsign001c.mdl",
"models/props_c17/streetsign002b.mdl",
"models/props_c17/streetsign003b.mdl",
"models/props_c17/streetsign004e.mdl",
"models/props_c17/streetsign004f.mdl",
"models/props_c17/streetsign005b.mdl",
"models/props_c17/streetsign005c.mdl",
"models/props_c17/streetsign005d.mdl",
"models/props_c17/BriefCase001a.mdl",
"models/props_c17/SuitCase001a.mdl",
"models/props_c17/SuitCase_Passenger_Physics.mdl",
"models/props_c17/tools_wrench01a.mdl",
"models/props_canal/mattpipe.mdl",
"models/props_c17/TrapPropeller_Blade.mdl",
"models/props_c17/TrapPropeller_Engine.mdl",
"models/props_c17/TrapPropeller_Lever.mdl",
"models/props_junk/harpoon002a.mdl",
"models/props_junk/Shovel01a.mdl",
"models/props_c17/pushbroom.mdl",
"models/props_junk/meathook001a.mdl",
"models/props_c17/tv_monitor01.mdl",
"models/props_canal/canalmap001.mdl",
"models/props_combine/breenbust.mdl",
"models/props_combine/breenchair.mdl",
"models/props_combine/breenclock.mdl",
"models/props_combine/breendesk.mdl",
"models/props_combine/breenglobe.mdl",
"models/props_combine/combine_interface001.mdl",
"models/props_combine/combine_intmonitor001.mdl",
"models/props_combine/combine_monitorbay.mdl",
"models/props_combine/CombineThumper001a.mdl",
"models/props_combine/CombineThumper002.mdl",
"models/props_combine/combinetower001.mdl",
"models/props_combine/health_charger001.mdl",
"models/props_combine/suit_charger001.mdl",
"models/props_doors/door03_slotted_left.mdl",
"models/props_interiors/BathTub01a.mdl",
"models/props_interiors/Furniture_chair01a.mdl",
"models/props_interiors/Furniture_chair03a.mdl",
"models/props_interiors/Furniture_Couch01a.mdl",
"models/props_interiors/Furniture_Couch02a.mdl",
"models/props_interiors/Furniture_Lamp01a.mdl",
"models/props_interiors/Furniture_Desk01a.mdl",
"models/props_interiors/Furniture_shelf01a.mdl",
"models/props_interiors/Furniture_Vanity01a.mdl",
"models/props_interiors/refrigerator01a.mdl",
"models/props_interiors/refrigeratorDoor01a.mdl",
"models/props_interiors/refrigeratorDoor02a.mdl",
"models/props_interiors/SinkKitchen01a.mdl",
"models/props_interiors/VendingMachineSoda01a.mdl",
"models/props_interiors/VendingMachineSoda01a_door.mdl",
"models/props_junk/bicycle01a.mdl",
"models/props_junk/garbage128_composite001a.mdl",
"models/props_junk/garbage128_composite001b.mdl",
"models/props_junk/garbage128_composite001c.mdl",
"models/props_junk/garbage128_composite001d.mdl",
"models/props_junk/garbage256_composite001a.mdl",
"models/props_junk/garbage256_composite001b.mdl",
"models/props_junk/garbage256_composite002a.mdl",
"models/props_junk/garbage256_composite002b.mdl",
"models/props_junk/garbage_bag001a.mdl",
"models/props_junk/garbage_carboard002a.mdl",
"models/props_junk/garbage_coffeemug001a.mdl",
"models/props_junk/PopCan01a.mdl",
"models/props_junk/glassjug01.mdl",
"models/props_junk/GlassBottle01a.mdl",
"models/props_junk/garbage_glassbottle003a.mdl",
"models/props_junk/garbage_glassbottle001a.mdl",
"models/props_junk/garbage_glassbottle002a.mdl",
"models/props_junk/garbage_plasticbottle003a.mdl",
"models/props_junk/garbage_metalcan001a.mdl",
"models/props_junk/garbage_metalcan002a.mdl",
"models/props_junk/garbage_milkcarton001a.mdl",
"models/props_junk/garbage_milkcarton002a.mdl",
"models/props_junk/garbage_newspaper001a.mdl",
"models/props_junk/garbage_plasticbottle001a.mdl",
"models/props_junk/garbage_plasticbottle002a.mdl",
"models/props_lab/jar01a.mdl",
"models/props_lab/jar01b.mdl",
"models/props_junk/garbage_takeoutcarton001a.mdl",
"models/props_junk/plasticbucket001a.mdl",
"models/props_junk/metal_paintcan001a.mdl",
"models/props_junk/metal_paintcan001b.mdl",
"models/props_junk/MetalBucket01a.mdl",
"models/props_junk/MetalBucket02a.mdl",
"models/props_junk/metalgascan.mdl",
"models/props_junk/gascan001a.mdl",
"models/props_junk/PlasticCrate01a.mdl",
"models/props_junk/ravenholmsign.mdl",
"models/props_junk/sawblade001a.mdl",
"models/props_junk/Shoe001a.mdl",
"models/props_junk/terracotta01.mdl",
"models/props_lab/cactus.mdl",
"models/props_junk/TrashBin01a.mdl",
"models/props_junk/TrafficCone001a.mdl",
"models/props_junk/watermelon01.mdl",
"models/props_junk/Wheebarrow01a.mdl",
"models/props_lab/bewaredog.mdl",
"models/props_lab/binderblue.mdl",
"models/props_lab/binderbluelabel.mdl",
"models/props_lab/bindergraylabel01a.mdl",
"models/props_lab/bindergreen.mdl",
"models/props_lab/bindergraylabel01b.mdl",
"models/props_lab/bindergreenlabel.mdl",
"models/props_lab/binderredlabel.mdl",
"models/props_lab/blastwindow.mdl",
"models/props_lab/box01a.mdl",
"models/props_lab/box01b.mdl",
"models/props_lab/chess.mdl",
"models/props_lab/citizenradio.mdl",
"models/props_lab/clipboard.mdl",
"models/props_lab/corkboard001.mdl",
"models/props_lab/corkboard002.mdl",
"models/props_lab/crematorcase.mdl",
"models/props_lab/desklamp01.mdl",
"models/props_lab/eyescanner.mdl",
"models/props_lab/frame001a.mdl",
"models/props_lab/frame002a.mdl",
"models/props_lab/harddrive02.mdl",
"models/props_lab/harddrive01.mdl",
"models/props_lab/headcrabprep.mdl",
"models/props_lab/hevplate.mdl",
"models/props_lab/huladoll.mdl",
"models/props_lab/kennel_physics.mdl",
"models/props_lab/partsbin01.mdl",
"models/props_lab/monitor01a.mdl",
"models/props_lab/monitor01b.mdl",
"models/props_lab/monitor02.mdl",
"models/props_c17/computer01_keyboard.mdl",
"models/props_c17/consolebox01a.mdl",
"models/props_c17/consolebox03a.mdl",
"models/props_c17/consolebox05a.mdl",
"models/props_lab/reciever01a.mdl",
"models/props_lab/reciever01b.mdl",
"models/props_lab/reciever01c.mdl",
"models/props_lab/reciever01d.mdl",
"models/props_lab/reciever_cart.mdl",
"models/props_lab/securitybank.mdl",
"models/props_lab/servers.mdl",
"models/props_lab/plotter.mdl",
"models/props_lab/tpplug.mdl",
"models/props_lab/tpplugholder_single.mdl",
"models/props_lab/tpplugholder.mdl",
"models/props_lab/workspace001.mdl",
"models/props_lab/workspace002.mdl",
"models/props_lab/workspace003.mdl",
"models/props_lab/workspace004.mdl",
"models/props_trainstation/BenchOutdoor01a.mdl",
"models/props_trainstation/bench_indoor001a.mdl",
"models/props_trainstation/payphone001a.mdl",
"models/props_trainstation/payphone_reciever001a.mdl",
"models/props_trainstation/traincar_seats001.mdl",
"models/props_trainstation/trainstation_clock001.mdl",
"models/props_vehicles/carparts_axel01a.mdl",
"models/props_vehicles/carparts_door01a.mdl",
"models/props_vehicles/carparts_muffler01a.mdl",
"models/props_vehicles/carparts_tire01a.mdl",
"models/props_vehicles/carparts_wheel01a.mdl"
        }
    }
}

