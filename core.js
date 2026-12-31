// RandomAd interchangeable core. Edit + push this file; the installed app
// fetches it fresh on every launch. No rebuild, no re-sign.
var CORE_VERSION = 12;

var ADVERTISERS = ["walmart.com","target.com","nike.com","bestbuy.com","homedepot.com",
 "lowes.com","costco.com","mcdonalds.com","adidas.com","samsung.com","apple.com",
 "lego.com","amazon.com","ikea.com","starbucks.com","dominos.com","ford.com",
 "toyota.com","disney.com","netflix.com","spotify.com","airbnb.com","booking.com","expedia.com",
 "pizzahut.com","tacobell.com","wendys.com","burgerking.com","subway.com","chipotle.com",
 "dunkindonuts.com","kfc.com","popeyes.com","arbys.com","sonicdrivein.com","dairyqueen.com",
 "kroger.com","walgreens.com","cvs.com","riteaid.com","dollargeneral.com","dollartree.com",
 "macys.com","kohls.com","nordstrom.com","gap.com","oldnavy.com","hm.com","zara.com",
 "nike.com","puma.com","newbalance.com","underarmour.com","lululemon.com","footlocker.com",
 "microsoft.com","google.com","meta.com","dell.com","hp.com","lenovo.com","asus.com",
 "lg.com","sony.com","bose.com","jbl.com","gopro.com","dyson.com","sharkninja.com",
 "chevrolet.com","honda.com","nissanusa.com","hyundaiusa.com","kia.com","jeep.com",
 "subaru.com","mazdausa.com","volkswagen.com","bmwusa.com","mercedes-benz.com","audiusa.com",
 "tesla.com","rivian.com","carmax.com","carvana.com","autozone.com","oreillyauto.com",
 "hilton.com","marriott.com","hyatt.com","ihg.com","wyndhamhotels.com","choicehotels.com",
 "delta.com","aa.com","united.com","southwest.com","jetblue.com","alaskaair.com",
 "hulu.com","hbo.com","paramountplus.com","peacocktv.com","disneyplus.com","primevideo.com",
 "xbox.com","playstation.com","nintendo.com","ea.com","ubisoft.com","epicgames.com",
 "roblox.com","minecraft.net","steam.com","twitch.tv","youtube.com","tiktok.com",
 "verizon.com","att.com","t-mobile.com","xfinity.com","spectrum.com","cox.com",
 "chase.com","bankofamerica.com","wellsfargo.com","capitalone.com","citi.com","amex.com",
 "paypal.com","venmo.com","cashapp.com","turbotax.com","hrblock.com","geico.com",
 "progressive.com","statefarm.com","allstate.com","libertymutual.com","usaa.com",
 "petsmart.com","petco.com","chewy.com","sephora.com","ulta.com","bathandbodyworks.com",
 "wayfair.com","overstock.com","chewy.com","etsy.com","ebay.com","shopify.com",
 "doordash.com","ubereats.com","grubhub.com","instacart.com","lyft.com","uber.com",
 "planetfitness.com","anytimefitness.com","peloton.com","fitbit.com","garmin.com",
 "coca-cola.com","pepsi.com","redbull.com","monsterenergy.com","gatorade.com",
 "hersheys.com","nestle.com","kraftheinzcompany.com","generalmills.com","kelloggs.com"];

function pick(a) { return a[Math.floor(Math.random() * a.length)]; }

// Obscure pool: infomercial, DTC, mobile-game, supplement, regional-chain
// and otherwise nonsensical advertisers. The weirder, the better.
var OBSCURE_ADVERTISERS = ["flexseal.com","mypillow.com","copperfit.com","shamwow.com",
 "oxiclean.com","squattypotty.com","poopourri.com","lumedeodorant.com","manscaped.com",
 "drsquatch.com","nativecos.com","quip.com","bombas.com","allbirds.com","warbyparker.com",
 "casper.com","purple.com","nectarsleep.com","helixsleep.com","saatva.com","leesa.com",
 "puffy.com","dreamcloudsleep.com","tuftandneedle.com","playrix.com","king.com",
 "zynga.com","supercell.com","hoyoverse.com","lilithgames.com","plarium.com",
 "raidshadowlegends.com","scopely.com","nianticlabs.com","jamcity.com","wooga.com",
 "voodoo.io","ketchapp.com","drinkag1.com","ritual.com","hims.com","forhers.com",
 "keeps.com","ro.co","nurx.com","goli.com","bloomnutrition.com","transparentlabs.com",
 "gorillamind.com","buckedup.com","ghostlifestyle.com","nordvpn.com","expressvpn.com",
 "surfshark.com","protonvpn.com","cyberghostvpn.com","privateinternetaccess.com",
 "mcafee.com","norton.com","lifelock.com","aura.com","incogni.com","dave.com",
 "chime.com","sofi.com","affirm.com","klarna.com","afterpay.com","creditkarma.com",
 "experian.com","nerdwallet.com","rocketmortgage.com","better.com","lendingtree.com",
 "freedomdebtrelief.com","nationaldebtrelief.com","match.com","eharmony.com","zoosk.com",
 "plentyoffish.com","bumble.com","hinge.co","tinder.com","farmersonly.com",
 "christianmingle.com","ourtime.com","silversingles.com","angi.com","thumbtack.com",
 "leafilter.com","gutterhelmet.com","renewalbyandersen.com","bathfitter.com",
 "jacuzzi.com","safelite.com","terminix.com","orkin.com","trugreen.com","barkbox.com",
 "thefarmersdog.com","ollie.com","spotandtango.com","hellofresh.com","blueapron.com",
 "factor75.com","hungryroot.com","misfitsmarket.com","butcherbox.com","goldbelly.com",
 "omahasteaks.com","masterclass.com","skillshare.com","udemy.com","coursera.org",
 "duolingo.com","babbel.com","rosettastone.com","chegg.com","grammarly.com",
 "quizlet.com","tubitv.com","pluto.tv","crunchyroll.com","shudder.com","britbox.com",
 "acorn.tv","curiositystream.com","nebula.tv","dropout.tv","hopper.com","kayak.com",
 "skyscanner.com","cheapoair.com","justfly.com","kiwi.com","momondo.com","trivago.com",
 "vrbo.com","hipcamp.com","outdoorsy.com","rvshare.com","carshield.com",
 "endurancewarranty.com","edmunds.com","kbb.com","cargurus.com","cars.com",
 "autotrader.com","rockauto.com","tirerack.com","discounttire.com","jiffylube.com",
 "valvoline.com","whataburger.com","in-n-out.com","culvers.com","raisingcanes.com",
 "chick-fil-a.com","shakeshack.com","fiveguys.com","wingstop.com","zaxbys.com",
 "bojangles.com","hardees.com","carlsjr.com","jackinthebox.com","deltaco.com",
 "elpolloloco.com","qdoba.com","jimmyjohns.com","jerseymikes.com","firehousesubs.com",
 "potbelly.com","panerabread.com","pandaexpress.com","olivegarden.com","redlobster.com",
 "outback.com","texasroadhouse.com","cheesecakefactory.com","ihop.com","dennys.com",
 "wafflehouse.com","crackerbarrel.com","goldencorral.com","harborfreight.com",
 "northerntool.com","tractorsupply.com","ruralking.com","ollies.us","biglots.com",
 "fivebelow.com","rossstores.com","tjmaxx.com","marshalls.com","homegoods.com",
 "athome.com","article.com","burrow.com","westelm.com","potterybarn.com",
 "crateandbarrel.com","cb2.com","fentybeauty.com","glossier.com","drunkelephant.com",
 "theordinary.com","cerave.com","cetaphil.com","neutrogena.com","olay.com",
 "maybelline.com","revlon.com","covergirl.com","elfcosmetics.com","nyxcosmetics.com",
 "morphe.com","colourpop.com","kyliecosmetics.com","rarebeauty.com","soldejaneiro.com",
 "ouai.com","olaplex.com","remarkable.com","supernote.com","boox.com","frame.work",
 "system76.com","fairphone.com","nothing.tech","oneplus.com","motorola.com","tcl.com",
 "vizio.com","roku.com","draftkings.com","fanduel.com","betmgm.com","fanatics.com",
 "budweiser.com","coorslight.com","millerlite.com","michelobultra.com","coronausa.com",
 "heineken.com","jackdaniels.com","titosvodka.com","casamigos.com","patrontequila.com",
 "whiteclaw.com","highnoonspirits.com","temu.com","shein.com","wish.com","aliexpress.com",
 "dhgate.com","banggood.com","gearbest.com","lightinthebox.com","jcrew.com",
 "bananarepublic.com","abercrombie.com","hollisterco.com","ae.com","urbanoutfitters.com",
 "anthropologie.com","freepeople.com","lulus.com","princesspolly.com","fashionnova.com",
 "prettylittlething.com","boohoo.com","asos.com","zalando.com","farfetch.com",
 "ssense.com","stockx.com","goat.com","grailed.com","poshmark.com","mercari.com",
 "depop.com","offerup.com","nextdoor.com","ring.com","simplisafe.com","adt.com",
 "vivint.com","brinks.com","arlo.com","wyze.com","eufy.com","blinkforhome.com",
 "ecovacs.com","irobot.com","sharkclean.com","bissell.com","hoover.com","dyson.com",
 "ninjakitchen.com","instantpot.com","vitamix.com","blendtec.com","kitchenaid.com",
 "cuisinart.com","keurig.com","nespresso.com","breville.com","sodastream.com",
 "yeti.com","hydroflask.com","stanley1913.com","owala.com","camelbak.com",
 "thermos.com","igloocoolers.com","rticoutdoors.com","pelicancases.com"];

// Generative pool: invented DTC-sounding domains. Most have no ads and the
// attempt just rerolls; the ones that hit are gloriously nonsensical.
// 44 x 73 x 20 x 10 = ~642k possible sites, growing with every word added.
var GEN_A = ["turbo","mega","ultra","hyper","quantum","eco","bio","nano","pro","max",
 "super","insta","snap","click","happy","lucky","golden","prime","royal","cosmic",
 "laser","power","flex","glow","pure","fresh","smart","rapid","swift","bold","epic",
 "zen","aura","nova","orbit","pixel","rocket","thunder","crystal","velvet","amber",
 "maple","solar","lunar"];
var GEN_B = ["blender","pillow","socks","wallet","lamp","chair","shoes","teeth","hair",
 "skin","gut","sleep","money","crypto","fitness","yoga","coffee","tea","snack","pet",
 "dog","cat","car","home","garden","travel","dating","quiz","game","app","box","kit",
 "club","hub","lab","works","forge","nest","wave","pulse","boost","trim","shine",
 "sculpt","melt","burn","freeze","spray","patch","drops","gummies","powder","serum",
 "cream","brush","razor","watch","ring","band","mat","ball","cube","pod","drone","bot",
 "coin","cash","loan","credit","shield","guard","safe","lock"];
var GEN_SUFFIX = ["","","","","pro","max","x","ly","ify","hub","co","labs","direct",
 "now","today","usa","shop","store","deals","official"];
var GEN_TLD = [".com",".com",".com",".com",".io",".co",".shop",".store",".online",".site"];

function genDomain() {
  return pick(GEN_A) + pick(GEN_B) + pick(GEN_SUFFIX) + pick(GEN_TLD);
}

// Learned pool: sites the shell has stored on-device. Every successful
// find adds the winning advertiser plus one fresh generated candidate
// (plan.nextCandidate), so the pool grows by at least one per ad found.
// Shell injects LEARNED_ADVERTISERS before calling plan(); older shells
// don't, and the pool simply stays empty there.
function learnedPool() {
  return (typeof LEARNED_ADVERTISERS !== "undefined" &&
          LEARNED_ADVERTISERS && LEARNED_ADVERTISERS.length)
    ? LEARNED_ADVERTISERS : [];
}

function pickAdvertiser() {
  var learned = learnedPool();
  var roll = Math.random();
  if (learned.length && roll < 0.30)
    return { domain: pick(learned), source: "learned" };
  if (roll < (learned.length ? 0.75 : 0.60))
    return { domain: pick(OBSCURE_ADVERTISERS), source: "obscure" };
  if (roll < 0.95)
    return { domain: pick(ADVERTISERS), source: "main" };
  return { domain: genDomain(), source: "generated" };
}

// Intentionally spammy email subjects: fixed classics plus opener/core/closer
// combos (28 x 50 x 26 = ~36k combinations). Edit here, no rebuild needed
// once the shell reads plan.subject.
var SUBJECT_OPENERS = ["CONGRATS!!","URGENT:","BREAKING:","WARNING:","FINAL NOTICE:",
 "SHOCKING:","EXCLUSIVE:","LIMITED TIME ONLY:","ACT NOW:","DO NOT DELETE:",
 "OPEN IMMEDIATELY:","You've been SELECTED:","As seen on TV:","Doctors HATE this:",
 "Scientists are STUNNED:","Local mom discovers","Banks are FURIOUS:",
 "The government doesn't want you to know:","100% REAL:","NO SCAM:","FREE*",
 "WINNER:","IMPORTANT!!!","ATTENTION:","Last chance:","Miracle breakthrough:",
 "They tried to BAN this:","Revealed at last:"];
var SUBJECT_CORES = ["one weird trick to melt belly fat overnight",
 "one weird trick to whiten your teeth in 5 minutes",
 "one weird trick to make $5,000 a week from your couch",
 "one weird trick to regrow your hair by Tuesday",
 "one weird trick to pay off your mortgage in 3 days",
 "one weird trick to boost your credit score 200 points",
 "one weird trick to fall asleep in 8 seconds",
 "one weird trick to look 20 years younger",
 "one weird trick to double your phone battery",
 "one weird trick to get free gift cards forever",
 "this simple trick to shrink your pores instantly",
 "this simple trick to unclog anything in seconds",
 "the secret to earning passive income while you sleep",
 "the secret ingredient in your kitchen that changes EVERYTHING",
 "what happens next will SHOCK you",
 "what she found in her attic left everyone speechless",
 "number 7 will blow your mind","number 3 made us cry",
 "you have (1) unclaimed prize waiting",
 "your name was drawn in our monthly giveaway",
 "a local dad earns $8,437/month with this method",
 "a grandma from Ohio discovered this loophole",
 "this vegetable is actually destroying your body",
 "this common household item is secretly toxic",
 "why you should NEVER charge your phone at night",
 "why dentists are begging you to stop doing this",
 "the 5-second morning ritual that changes everything",
 "eat this before bed and watch what happens",
 "put a spoon under your pillow and see what happens",
 "rich people don't want you to know this loophole",
 "the coupon trick stores are trying to hide",
 "how to get paid to watch videos all day",
 "how to turn $10 into $10,000 (legally??)",
 "your horoscope says today is THE day",
 "a secret admirer has sent you something",
 "you've won a free cruise (just pay shipping)",
 "claim your free iPhone before they're gone",
 "your warranty is about to expire",
 "make money fast working from home",
 "lose weight fast with this one fruit",
 "your computer is running slow for one reason",
 "this app pays you just for walking",
 "the battery hack phone companies hate",
 "how to get unlimited everything for free",
 "a millionaire's morning routine exposed",
 "the toothpaste trick that went viral",
 "why everyone is putting foil on their doorknob",
 "this $2 item is selling out everywhere",
 "the pillow trick for perfect sleep",
 "how to remember everything you read"];
var SUBJECT_CLOSERS = ["!!!","(number 7 will SHOCK you)","(NOT CLICKBAIT)",
 "(gone wrong)","100% REAL NO SCAM","send to all of your friends",
 "forward to 10 friends for good luck","offer ends in 10 minutes",
 "while supplies last","*terms and conditions apply","*not actually free",
 "you won't believe #4","doctors are speechless","click before it's deleted",
 "this expires TONIGHT","no purchase necessary*","results may vary wildly",
 "as seen nowhere on TV","your friends already claimed theirs",
 "don't be the last to know","this changes EVERYTHING","(emotional)","(real)",
 "hurry, only 3 left!!","share before they take it down",""];
var SUBJECTS = ["SEND TO ALL OF YOUR FRIENDS",
 "FORWARD THIS TO 10 PEOPLE OR ELSE",
 "Send this to 10 friends in the next 10 minutes for good luck",
 "If you don't forward this, 7 years of bad luck",
 "AOL will send you $100 for forwarding this email",
 "Bill Gates is giving away his fortune (forward this)",
 "You won't BELIEVE what happens next!",
 "She opened the door and you won't believe what happened next",
 "He put a grape in the microwave. What happened next stunned scientists",
 "One weird trick to lose belly fat (doctors hate him!)",
 "Local man discovers one weird trick, doctors are FURIOUS",
 "CONGRATULATIONS! You've been selected!",
 "YOU'RE OUR 1,000,000TH VISITOR!!!",
 "Claim your prize NOW!!!",
 "FREE FREE FREE (just pay $49.99 shipping)",
 "URGENT: your immediate response is required",
 "Re: Re: Re: Fwd: Fwd: Fwd: READ THIS!!!",
 "Fwd: Fwd: Fwd: this is so true lol",
 "DO NOT OPEN THIS EMAIL (you opened it)",
 "This email will self-destruct in 10 seconds",
 "Your lucky number is 7. Forward to keep the luck",
 "Make a wish and send this to 10 people",
 "An angel is watching over you, pass it on",
 "If you love your mom, forward this",
 "98% of people can't read this without crying",
 "Test your IQ with this one question!!!",
 "Your results are in!!!",
 "You have (3) new messages waiting",
 "Someone has a crush on you!!!",
 "Find out who viewed your profile!!!",
 "Hot deal alert: 90% OFF everything (today only)",
 "Your cart misses you!!!",
 "We miss you! Come back for 5% off*",
 "Last chance to save (again)",
 "Sale ends soon (it never ends)",
 "BUY NOW PAY LATER FOREVER",
 "0% APR* (*for 3 minutes)",
 "You qualify for a loan you didn't ask for",
 "Your pre-approval is waiting!!!",
 "Refinance everything you own TODAY",
 "Work from home, make $10,000/week, no experience",
 "Be your own boss!!! (terms apply)",
 "Join my team, it's not a pyramid, it's a triangle",
 "Essential oils cured my everything",
 "This crystal will fix your life",
 "Your chakras are misaligned (open to fix)",
 "Mercury is in retrograde and it's YOUR fault",
 "The moon has a message for you",
 "Open for a surprise!!! (it's this email)"];

function pickSubject() {
  if (Math.random() < 0.4) return pick(SUBJECTS);
  var closer = pick(SUBJECT_CLOSERS);
  return pick(SUBJECT_OPENERS) + " " + pick(SUBJECT_CORES) +
    (closer ? " " + closer : "");
}

// Called by the native shell each time the button is tapped.
// Returns a JSON string describing one fetch plan.
function plan() {
  var picked = pickAdvertiser();
  var advertiser = picked.domain;
  // Video-first: attempts 1-12 video only, then image fallback so a fetch
  // still lands something. Shell injects ATTEMPT (1-based).
  var attempt = (typeof ATTEMPT !== "undefined" && ATTEMPT) ? ATTEMPT : 1;
  var format = attempt <= 12 ? 3 : pick([2, 2, 3]);
  return JSON.stringify({
    coreVersion: CORE_VERSION,
    advertiser: advertiser,
    advertiserSource: picked.source,
    nextCandidate: genDomain(),
    format: format,
    tries: 24,
    endpoint: "https://adstransparency.google.com/anji/_/rpc/SearchService/SearchCreatives?authuser=",
    payload: JSON.stringify({"2":40,"3":{"4":format,"8":[2840],
      "12":{"1":advertiser,"2":true}},"7":{"1":1,"2":0,"3":2840}}),
    imagePattern: "(?:https://tpc\\.googlesyndication\\.com/(?:archive/)?simgad/[0-9]+|https://displayads-formats\\.googleusercontent\\.com/ads/preview/content\\.js[^\"'\\s<]*)",
    videoPattern: "https://displayads-formats\\.googleusercontent\\.com/ads/preview/content\\.js[^\"'\\s<]*",
    bundlePattern: "https://[^\"'\\s\\\\]+\\.mp4[^\"'\\s\\\\]*",
    // YouTube-embed creatives: shell extracts the ID and fetches a real
    // mp4 from Jack's Oracle yt-dlp endpoint (token entered in-app).
    youtubePattern: "(?:youtube\\.com/(?:embed/|watch\\?v=|shorts/)|youtu\\.be/|ytimg\\.com/vi/|\"videoId\"\\s*:\\s*\")([A-Za-z0-9_-]{11})",
    ytEndpoint: "https://sleepmentalsystem.duckdns.org/ytad/",
    // Image quality filters, tuned here so changes are a core swap,
    // not a rebuild. whiteMax/flatMax: reject if that share of sampled
    // pixels is near-white / one dominant color. rejectAlpha: logo PNGs.
    // rejectStills: video plans never accept thumbnail images.
    // videoOnly: shell must not fall back to a bundle image when no mp4
    // is found (that fallback is where poster frames slip in).
    filters: { whiteMax: 0.80, flatMax: 0.65, rejectAlpha: true, rejectStills: true, videoOnly: format === 3 },
    messageBody: "",
    subject: pickSubject(),
    fetchLabel: "Random Ad",
    sendLabel: "Send"
  });
}
