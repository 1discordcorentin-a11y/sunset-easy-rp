-- oink.industries
-- lua source: lua/autorun/client/cl_init.lua
if !CLIENT then return end

local models = {
    ["Construction"] = {
    "models/hunter_expanded/doorway/doorwaydouble3x3x025.mdl",
    "models/hunter_expanded/doorway/doorway3x3x025.mdl",
	"models/hunter_expanded/doorway/jailcell.mdl",
    "models/hunter_expanded/window/window2x3x025.mdl",
	"models/hunter_expanded/window/blastwindow.mdl",
	"models/hunter_expanded/window/jailwindow.mdl"
    },
    ["Props Roleplay"] = {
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
    },
}

hook.Add("PopulateContent", "expanded_props", function(pnlc, tree)

    local node1 = tree:AddNode("Sunset G Construction", "icon16/wrench.png")

    local ViewPanel = vgui.Create("ContentContainer", pnlc)
    ViewPanel:SetVisible(false)

    for k, z in SortedPairs(models) do
        local node = node1:AddNode(k)
        node.DoClick = function()
            ViewPanel:Clear(true)

            local label = vgui.Create("ContentHeader", container) label:SetText(k)
            ViewPanel:Add(label)

            for _, v in ipairs(z) do
                local ico = spawnmenu.GetContentType("model")
                if ico then ico(ViewPanel, {model = v}) end
            end
            pnlc:SwitchPanel(ViewPanel)
        end
    end
end)
