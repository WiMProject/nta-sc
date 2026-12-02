--[[
  NTA / core.lua
  Database kategori, deteksi kategori, submitter remote, state.
  Bagian dari project NTA - jalan lewat dist/main.lua
]]

if getgenv and getgenv().NTA_ACTIVE then
    warn("[NTA] Script masih aktif. Klik UNLOAD dulu / restart executor sebelum execute ulang.")
    return
end
if getgenv then getgenv().NTA_ACTIVE = true end

local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local PG = Players.LocalPlayer:WaitForChild("PlayerGui")

local Config = {
    Delay = 0.10,
    MaxAnswers = 999,
    AutoStartOnRound = true,
    SkipDuplicates = true,
    ToastDuration = 2
}

local State = {
    on = false, cat = nil, running = false,
    sent = 0, total = 0, ci = 0, di = 1,
    delay = Config.Delay, seen = {}, failed = {}
}

local logSink = nil
local logLines = {}
local function log(msg)
    msg = tostring(msg)
    logLines[#logLines + 1] = msg
    if #logLines > 80 then table.remove(logLines, 1) end
    print("[NTA] " .. msg)
    if logSink then pcall(function() logSink(msg, logLines) end) end
end

local S = State
local DELAYS = {0.08, 0.10, 0.15, 0.25, 0.40}

local function setLogSink(fn) logSink = fn end
local function getLog() return logLines end

local progressSink = nil
local function setProgressSink(fn) progressSink = fn end

local catSink = nil
local function setCatSink(fn) catSink = fn end

local autoLoopAlive = true
local lastAutoKey = nil

local resetMovement = nil

local function shutdown()
    autoLoopAlive = false
    if resetMovement then pcall(resetMovement) end
    State.on = false
    State.running = false
    State.cat = nil
    if getgenv then getgenv().NTA_ACTIVE = nil end
    log("UNLOADED")
end

-- ============================================================
-- RARITY LEARNER: catat word -> poin dari RoundAnswer server
-- ============================================================
local RARITY = {}
local learnedCount = 0
pcall(function()
    local remotes = RS:WaitForChild("Remotes")
    local ra = remotes:FindFirstChild("RoundAnswer")
    if ra and ra:IsA("RemoteEvent") then
        ra.OnClientEvent:Connect(function(payload)
            if type(payload) ~= "table" then return end
            local word, points = payload.word, payload.points
            if type(word) == "string" and type(points) == "number" and points >= 1 and points <= 3 then
                if type(RARITY) ~= "table" then return end
                if type(DB) ~= "table" or type(S.cat) ~= "string" then return end
                local list = DB[S.cat]
                if type(list) ~= "table" then return end
                if RARITY[word] ~= points then
                    RARITY[word] = points
                    learnedCount = learnedCount + 1
                    local exists = false
                    for _, w in ipairs(list) do if w == word then exists = true break end end
                    if not exists then table.insert(list, word) end
                    if learnedCount <= 5 or learnedCount % 10 == 0 then
                        log("RARITY + " .. word .. " = " .. points .. " poin (total " .. learnedCount .. ")")
                    end
                end
            end
        end)
    end
end)

-- ============================================================
-- MOVEMENT
-- ============================================================
local Move = {
    WalkSpeed = 16,
    JumpPower = 50,
    Fly = false,
    Noclip = false,
    InfJump = true,
    Bhop = false,
    FlySpeed = 60
}

local character = Players.LocalPlayer.Character or Players.LocalPlayer.CharacterAdded:Wait()
local humanoid = character:FindFirstChildOfClass("Humanoid")
local rootPart = character:FindFirstChild("HumanoidRootPart")
local bv = nil

Players.LocalPlayer.CharacterAdded:Connect(function(char)
    character = char
    humanoid = char:WaitForChild("Humanoid", 5)
    rootPart = char:WaitForChild("HumanoidRootPart", 5)
    bv = nil
end)

local function ensureFly()
    if not rootPart then return nil end
    if bv and bv.Parent == rootPart then return bv end
    bv = Instance.new("BodyVelocity")
    bv.MaxForce = Vector3.new(1e5, 1e5, 1e5)
    bv.Velocity = Vector3.zero
    bv.Parent = rootPart
    return bv
end

local function stopFly()
    if bv then pcall(function() bv:Destroy() end) bv = nil end
end

local function setFly(on)
    Move.Fly = on
    if not on then stopFly() end
end

local function setNoclip(on)
    Move.Noclip = on
end

local UIS = game:GetService("UserInputService")
local jumpHeld = false

task.spawn(function()
    while autoLoopAlive do
        task.wait()
        pcall(function()
            if humanoid and humanoid.Parent then
                humanoid.WalkSpeed = Move.WalkSpeed
                humanoid.JumpPower = Move.JumpPower
                if Move.Noclip then
                    for _, part in ipairs(character:GetDescendants()) do
                        if part:IsA("BasePart") then part.CanCollide = false end
                    end
                end
                if Move.InfJump and jumpHeld and humanoid:GetState() ~= Enum.HumanoidStateType.Freefall then
                    humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
                end
            end
            if Move.Fly and rootPart then
                local v = ensureFly()
                if v then
                    local dir = Vector3.zero
                    if UIS:IsKeyDown(Enum.KeyCode.W) then dir = dir + rootPart.CFrame.LookVector end
                    if UIS:IsKeyDown(Enum.KeyCode.S) then dir = dir - rootPart.CFrame.LookVector end
                    if UIS:IsKeyDown(Enum.KeyCode.A) then dir = dir - rootPart.CFrame.RightVector end
                    if UIS:IsKeyDown(Enum.KeyCode.D) then dir = dir + rootPart.CFrame.RightVector end
                    if UIS:IsKeyDown(Enum.KeyCode.Space) then dir = dir + Vector3.new(0, 1, 0) end
                    if UIS:IsKeyDown(Enum.KeyCode.LeftControl) or UIS:IsKeyDown(Enum.KeyCode.C) then
                        dir = dir - Vector3.new(0, 1, 0)
                    end
                    if dir.Magnitude > 0 then dir = dir.Unit end
                    v.Velocity = dir * Move.FlySpeed
                end
            end
        end)
    end
end)

UIS.InputBegan:Connect(function(input, processed)
    if processed then return end
    if input.KeyCode == Enum.KeyCode.Space then jumpHeld = true end
end)
UIS.InputEnded:Connect(function(input)
    if input.KeyCode == Enum.KeyCode.Space then jumpHeld = false end
end)

resetMovement = function()
    Move.WalkSpeed = 16
    Move.JumpPower = 50
    setFly(false)
    setNoclip(false)
    Move.InfJump = true
    Move.Bhop = false
    if humanoid then
        pcall(function() humanoid.WalkSpeed = 16 humanoid.JumpPower = 50 end)
    end
    for _, part in ipairs(character:GetDescendants()) do
        if part:IsA("BasePart") then part.CanCollide = true end
    end
end

local function getMove() return Move end

local function getRarity() return RARITY, learnedCount end
local function sortByRarity(list)
    local sorted = {}
    for _, w in ipairs(list) do
        table.insert(sorted, { word = w, points = RARITY[w] or 0 })
    end
    table.sort(sorted, function(a, b)
        if a.points ~= b.points then return a.points > b.points end
        return a.word < b.word
    end)
    local out = {}
    for _, v in ipairs(sorted) do out[#out + 1] = v.word end
    return out
end

local function dumpRarity()
    local parts = {}
    for w, p in pairs(RARITY) do
        parts[#parts + 1] = string.format("[%d] = {word = \"%s\", points = %d}", p, w, p)
    end
    table.sort(parts)
    return "local RARITY = {\n" .. table.concat(parts, ",\n") .. "\n}"
end

pcall(function()
    for _, g in ipairs(PG:GetChildren()) do
        if g:IsA("ScreenGui") and g.Name:find("NTA_", 1, true) then g:Destroy() end
    end
end)

local DB = {
    animals = {"dog","cat","lion","tiger","elephant","giraffe","zebra","monkey","gorilla","bear","panda","wolf","fox","horse","cow","pig","sheep","goat","chicken","duck","goose","rabbit","mouse","rat","snake","lizard","frog","turtle","crocodile","alligator","shark","whale","dolphin","octopus","squid","crab","lobster","jellyfish","seahorse","penguin","owl","eagle","hawk","parrot","crow","raven","sparrow","pigeon","flamingo","peacock","ostrich","kangaroo","koala","sloth","capybara","otter","beaver","moose","deer","camel","llama","bat","squirrel","raccoon","hyena","cheetah","leopard","jaguar","walrus","seal","platypus","anteater"},
    snacks = {"pizza","fries","cake","chips","cookies","candy","chocolate","ice cream","burger","hotdog","sandwich","taco","popcorn","donut","pretzel","nachos","sushi","noodles","pasta","bread","cheese","eggs","bacon","pancakes","waffles","soup","salad","honey","jam","marshmallow","soda","juice","coffee","tea","milkshake","keripik","kue","tape","klepon","serabi","lumpia","risoles","pastel","martabak"},
    fruits = {"apple","banana","orange","grape","strawberry","watermelon","mango","pineapple","peach","pear","cherry","blueberry","kiwi","lemon","lime","coconut","papaya","guava","avocado","melon","plum","fig","pomegranate","durian","jackfruit","apel","pisang","jeruk","anggur","stroberi","semangka","mangga","nanas","persik","pir","kelapa","pepaya","jambu","alpukat","rambutan","longan","manggis","lychee"},
    vegetables = {"carrot","potato","tomato","onion","garlic","broccoli","cauliflower","cabbage","lettuce","spinach","cucumber","pepper","chili","eggplant","zucchini","pumpkin","corn","peas","beans","mushroom","radish","beet","celery","wortel","kentang","tomat","bawang","bawang putih","brokoli","kubis","selada","bayam","timun","cabai","terong","labu","jagung","kacang","jamur","lobak","seledri"},
    drinks = {"water","juice","soda","coffee","tea","milk","beer","wine","milkshake","smoothie","lemonade","energy drink","coconut water","bubble tea","cocktail","vodka","air","jus","kopi","teh","susu","limun","es teh","es kopi","susu kental","teh tarik","kopi susu","air kelapa","minuman energi","coklat panas","sirup","orange juice"},
    countries = {"indonesia","malaysia","singapore","thailand","vietnam","philippines","japan","china","korea","india","pakistan","iran","egypt","turkey","greece","italy","spain","france","germany","uk","russia","canada","usa","mexico","brazil","australia","nigeria","sweden","norway","jepang","filipina","amerika","inggris","perancis","jerman","italia","spanyol","rusia","kanada","brasil","mesir","turki","yunani","belanda","swiss"},
    capitals = {"london","paris","tokyo","beijing","moscow","washington","ottawa","canberra","berlin","madrid","rome","athens","cairo","delhi","seoul","jakarta","manila","bangkok","hanoi","singapore","dublin","lisbon","oslo","copenhagen","jakarta","roma","atena","kairo","singapura","dublin","oslo","kopenhagen","warsaw","prague","budapest","ankara","tehran"},
    anime = {"naruto","one piece","dragon ball","attack on titan","death note","fullmetal alchemist","bleach","hunter x hunter","one punch man","my hero academia","demon slayer","jujutsu kaisen","chainsaw man","spirited away","your name","pokemon","digimon","sailor moon","goku","luffy","sasuke","gojo","tanjiro","nezuko","vegeta","ichigo","natsu","lucy","levi","eren","mikasa","saitama","genos","deku","bakugo","all might","todoroki","denji","makima"},
    colors = {"red","blue","green","yellow","orange","purple","pink","black","white","gray","brown","cyan","magenta","lime","teal","navy","maroon","gold","silver","violet","indigo","turquoise","coral","merah","biru","hijau","kuning","jingga","ungu","hitam","putih","abu abu","coklat","emas","perak","muda","tua","cerah","gelap"},
    sports = {"football","soccer","basketball","baseball","tennis","badminton","volleyball","swimming","running","cycling","boxing","wrestling","hockey","golf","rugby","cricket","skiing","surfing","gymnastics","archery","karate","bowling","sepak bola","basket","tenis","bulutangkis","voli","renang","lari","bersepeda","tinju","gulat","hoki","golf","rugby","kriket","ski","selancar","senam","panahan","futsal"},
    birds = {"eagle","hawk","owl","parrot","crow","raven","sparrow","pigeon","flamingo","peacock","ostrich","penguin","swan","duck","goose","chicken","turkey","falcon","pelican","toucan","hummingbird","burung hantu","merpati","bebek","angsa","ayam","kalkun","elang","gagak","perkutut","kutilang","kolibri","merak"},
    insects = {"ant","bee","wasp","beetle","butterfly","moth","spider","scorpion","centipede","millipede","cockroach","cricket","grasshopper","dragonfly","ladybug","firefly","termite","mosquito","fly","caterpillar","semut","lebah","tawon","kumbang","kupu kupu","ngengat","laba laba","kalajengking","lipan","kecoa","jangkrik","belalang","capung","kepik","kunang kunang","rayap","nyamuk","lalat","ulat"},
    cars = {"toyota","honda","ford","bmw","mercedes","audi","tesla","nissan","hyundai","kia","mazda","subaru","volkswagen","porsche","ferrari","lamborghini","bugatti","chevrolet","jeep","mobil","motor","truk","bus","suv","sedan","coupe","hatchback","mobil sport","mewah","avanza","xenia","fortuner","corolla","civic","brio","agya","calya","sigra"},
    movies = {"avatar","titanic","inception","matrix","interstellar","avengers","iron man","batman","superman","spiderman","star wars","harry potter","jurassic park","toy story","frozen","moana","lion king","aladdin","beauty and the beast","shrek","minions","deadpool","joker","parasite","the godfather","pulp fiction","fight club","forrest gump","gladiator","home alone","finding nemo","the dark knight","spirited away","your name","up","inside out","coco"},
    school = {"math","science","history","english","geography","physics","chemistry","biology","art","music","computer","economics","literature","algebra","geometry","calculus","matematika","ipa","ips","sejarah","bahasa indonesia","bahasa inggris","geografi","fisika","kimia","biologi","seni","musik","komputer","ekonomi","sastra","osn","ujian","pelajaran","guru","murid","kelas","rapor","prakarya","pjok"},
    hospital = {"bandage","syringe","scalpel","stethoscope","thermometer","x-ray","cast","mask","glove","gown","bed","wheelchair","oxygen","defibrillator","sutures","gauze","cotton","medicine","pill","vaccine","ambulance","perban","suntikan","stetoskop","termometer","masker","sarung tangan","tempat tidur","kursi roda","oksigen","obat","pil","vaksin","ambulans","dokter","perawat","operasi","rontgen","resep","demam","batuk","sakit"},
    body = {"head","hair","face","eye","ear","nose","mouth","lip","tooth","tongue","jaw","neck","shoulder","arm","elbow","wrist","hand","finger","thumb","nail","chest","back","stomach","waist","hip","leg","knee","ankle","foot","toe","skin","bone","muscle","blood","heart","brain","lung","liver","kidney","kepala","rambut","wajah","mata","telinga","hidung","mulut","bibir","gigi","lidah","leher","bahu","lengan","siku","tangan","jari","kuku","dada","punggung","perut","pinggang","kaki","lutut","jari kaki","kulit","tulang","otot","darah","jantung","otak","paru paru","hati","ginjal","tenggorokan","dagu","pipi"},
    farm = {"cow","goat","sheep","pig","chicken","duck","goose","horse","rabbit","cat","dog","bee","turkey","bull","calf","lamb","foal","piglet","ram","ewe","camel","llama","alpaca","buffalo","sapi","kambing","domba","babi","ayam","bebek","angsa","kuda","kelinci","kucing","anjing","lebah","kalkun","banteng","anak sapi","anak domba","kandang","pakan","jerami","susu","telur","peternak","traktor","padang rumput"},
    sea = {"shark","whale","dolphin","octopus","squid","crab","lobster","jellyfish","seahorse","starfish","anemone","coral","sponge","salmon","tuna","swordfish","cod","halibut","trout","bass","catfish","carp","piranha","eel","stingray","manta ray","sea turtle","seal","sea lion","walrus","otter","penguin","narwhal","orca","hiu","paus","lumba lumba","gurita","cumi","kepiting","udang","ubur ubur","kuda laut","bintang laut","karang","ikan","mutiara","garam","ombak","pasir","terumbu","kapal","perahu"},
    plants = {"tree","flower","leaf","root","stem","grass","shrub","cactus","fern","moss","algae","rose","jasmine","orchid","lily","tulip","sunflower","bamboo","oak","pine","willow","pohon","bunga","daun","akar","batang","rumput","semak","kaktus","pakis","lumut","mawar","melati","anggrek","lili","tulip","bunga matahari","bambu","pohon mangga","pohon kelapa","tanaman hias","padi","gandum"},
    clothing = {"shirt","t shirt","pants","jeans","shorts","skirt","dress","jacket","coat","hoodie","sweater","cardigan","blazer","suit","tie","belt","sock","shoe","sneaker","boot","sandal","slipper","hat","cap","beanie","scarf","glove","vest","uniform","pajama","swimsuit","raincoat","baju","kaos","celana","rok","gaun","jaket","mantel","dasi","sabuk","kaos kaki","sepatu","topi","syal","sarung tangan","seragam","piyama","baju renang","baju hujan","kemeja"},
    electronics = {"phone","laptop","computer","tablet","tv","fan","fridge","ac","microwave","oven","rice cooker","iron","vacuum","camera","radio","speaker","headphone","charger","battery","lamp","mouse","keyboard","printer","flashdisk","usb","harddisk","router","modem","hp","telepon","kulkas","kipas","mesin cuci","setrika","kompor","televisi","monitor","drone","robot","jam tangan","smartwatch","playstation","xbox","nintendo"},
    weapons = {"sword","knife","dagger","spear","axe","hammer","mace","club","bat","bow","arrow","crossbow","gun","pistol","rifle","shotgun","grenade","bomb","rocket","cannon","catapult","slingshot","whip","chain","staff","shield","armor","pedang","pisau","tombak","kapak","palu","busur","panah","senjata api","granat","bom","ketapel","rantai","tongkat","perisai","baju besi","parang","keris","lembing","sumpit","peluru","katana","samurai"},
    jobs = {"doctor","nurse","teacher","police","firefighter","chef","farmer","engineer","architect","artist","musician","singer","dancer","actor","writer","journalist","lawyer","judge","detective","pilot","driver","captain","sailor","soldier","president","king","queen","mayor","scientist","professor","librarian","accountant","banker","cashier","manager","programmer","designer","mechanic","carpenter","plumber","electrician","barber","fisherman","merchant","athlete","referee","psychologist","dokter","perawat","guru","polisi","pemadam","koki","petani","insinyur","arsitek","seniman","penyanyi","penari","aktor","penulis","jurnalis","pengacara","hakim","detektif","pilot","sopir","kapten","pelaut","tentara","presiden","raja","ratu","ilmuwan","profesor","pustakawan","akuntan","bankir","kasir","manajer","programmer","desainer","mekanik","tukang kayu","tukang ledeng","tukang listrik","tukang cukur","nelayan","pedagang","atlet","wasit","psikolog"},
    green = {"hijau","green","katak","frog","rumput","grass","daun","leaf","timun","cucumber","brokoli","alpukat","apel hijau","kiwi","jambu","bayam","selada","kacang","kaktus","lidah buaya","penyu","kadal","ular","matcha","teh hijau","mint","lime","jeruk nipis","melon","anggur hijau","sayur hijau","yoshi","kermit","hulk","charmander","edamame"},
    blue = {"biru","blue","langit","sky","laut","sea","samudra","biru laut","biru dongker","navy","blueberry","cyan","azure","sapphire","jeans","denim","bendera biru","mobil biru","burung biru","kupu kupu biru","baju biru","biru muda","permata biru","air laut","danau","guci biru","payung biru","topi biru","sepatu biru","kucing biru","ikan biru"},
    red = {"merah","red","darah","blood","api","fire","mawar","rose","apel merah","strawberry","cherry","tomat","cabai","merah muda","pink","crimson","ruby","bendera merah","mobil merah","baju merah","kucing merah","ikan merah","bunga merah","merah menyala","merah tua","bibir","jantung","hati","kain merah","cat merah"},
    yellow = {"kuning","yellow","pisang","banana","lemon","emas","gold","mentega","keju","jagung","bunga matahari","sunflower","kuning telur","yolk","matahari","sun","mobil kuning","baju kuning","kuning cerah","pensil kuning","tulip","daun kuning","amber","topaz","saffron","lemonade","kain kuning"},
    white = {"putih","white","salju","snow","awan","cloud","susu","milk","beras","rice","tepung","flour","gula","sugar","garam","salt","kertas","paper","kapas","cotton","bulu","feather","gigi","tooth","kucing putih","mobil putih","baju putih","bunga putih","ivory","mutiara","pearl","perak","silver","tulang","bone","kain putih"},
    black = {"hitam","black","malam","night","gelap","dark","arang","charcoal","tinta","ink","kopi hitam","kucing hitam","raven","gagak","baju hitam","mobil hitam","hitam pekat","onyx","obsidian","eboni","bayangan","shadow","teh hitam","lumpur","mud","tanah","soil","rambut hitam","kain hitam","cat hitam"},
    fruitsveg = {"apple","banana","orange","grape","strawberry","watermelon","mango","pineapple","peach","pear","cherry","kiwi","lemon","coconut","papaya","avocado","apel","pisang","jeruk","anggur","stroberi","semangka","mangga","nanas","persik","kelapa","pepaya","jambu","alpukat","carrot","potato","tomato","onion","garlic","broccoli","cabbage","lettuce","spinach","cucumber","chili","eggplant","pumpkin","corn","peas","beans","mushroom","radish","celery","wortel","kentang","tomat","bawang","brokoli","kubis","selada","bayam","timun","cabai","terong","labu","jagung","kacang","jamur"},
    music = {"piano","guitar","violin","drum","flute","trumpet","saxophone","cello","bass","harp","organ","accordion","banjo","ukulele","mandolin","clarinet","trombone","tuba","harmonica","xylophone","marimba","cymbal","tambourine","gamelan","sitar","lute","keyboard","microphone","amplifier","speaker","headphones","piano digital","gitar listrik","gitar","biola","suling","terompet","harpa","akordion","orkestra","band","choir","konser","lagu","musik","not","nada"},
    instruments = {"piano","gitar","guitar","drum","biola","violin","suling","flute","trumpet","terompet","saxophone","cello","bass","harpa","organ","akordion","banjo","ukulele","mandolin","klarinet","trombone","tuba","harmonika","xylophone","marimba","simbal","tamborin","gamelan","sitar","lute","keyboard","mikrofon","amplifier","speaker","headphone","angklung","gong","kacapi","gendang","bedug","talempong","piano digital"},
    sportsequipment = {"ball","racket","bat","helmet","glove","pad","net","goal","hoop","puck","cue","club","board","ski","pole","boot","jersey","whistle","mat","rope","dumbbell","barbell","bola","raket","helm","sarung tangan","jaring","gawang","ring","papan","sepatu","peluit","matras","tali","beban","skiping rope","treadmill","sepeda"},
    carbrands = {"toyota","honda","ford","bmw","mercedes","audi","tesla","nissan","hyundai","kia","mazda","subaru","volkswagen","porsche","ferrari","lamborghini","bugatti","chevrolet","jeep","daihatsu","mitsubishi","suzuki","isuzu","peugeot","renault","volvo","jaguar","land rover","rolls royce","bentley","aston martin","maserati"},
    desserts = {"cake","donut","ice cream","pudding","brownie","cookie","pie","tart","muffin","cupcake","waffle","pancake","macaron","tiramisu","cheesecake","gelato","sorbet","candy","chocolate","marshmallow","kue","donat","es krim","puding","kue kering","pai","tiramisu","permen","coklat","cendol","bubur","tape","klepon","serabi","lapis legit","getuk","es teler","es campur"},
    animecharacters = {"naruto","luffy","goku","sasuke","gojo","itadori","tanjiro","nezuko","vegeta","piccolo","gohan","trunks","ichigo","rukia","erza","natsu","lucy","jellal","light yagami","ryuk","levi","eren","mikasa","armin","saitama","genos","mob","tatsumaki","king","deku","bakugo","all might","todoroki","denji","makima","power","pochita"},
    throwable = {"batu","rock","bola","ball","botol","bottle","kaleng","can","kertas","paper","pensil","pencil","buku","book","sepatu","shoe","sendok","spoon","garpu","fork","piring","plate","gelas","glass","kunci","key","dompet","wallet","telepon","phone","koin","coin","dadu","dice","paku","nail","palu","hammer","tas","bag","topi","hat","payung","umbrella","kayu","wood","ranting","stick","frisbee","boomerang","panah","arrow","lembing","javelin","bata","brick","basketball","football","tenis","shot put","discus","apel","jeruk","pisang","mangga","kelapa","durian","kursi","meja","remote","mouse","kamera","tulang","bantal"},
    fly = {"burung","bird","kupu kupu","butterfly","lebah","bee","tawon","wasp","capung","dragonfly","ngengat","moth","kelelawar","bat","pesawat","airplane","helikopter","helicopter","roket","rocket","satelit","satellite","meteor","balon","balloon","balon udara","layangan","kite","parasut","parachute","bulu","feather","sayap","wing","elang","eagle","burung hantu","owl","merpati","pigeon","camar","seagull","flamingo","merak","peacock","kolibri","naga","dragon","phoenix","griffin","pegasus","superman","peter pan","peri","fairy","malaikat","angel","lalat","nyamuk","glider"},
    morning = {"bangun tidur","sikat gigi","cuci muka","mandi","sarapan","minum kopi","minum teh","ganti baju","sisir rambut","cuci tangan","olahraga pagi","jalan pagi","baca koran","doa","regang","minum air","makan roti","telur","susu","bubur","kopi susu","alarm","bangun pagi","sholat subuh","senam","jogging","mandi pagi","gosok gigi","bersih bersih","menyiapkan sarapan"},
    weather = {"hujan","cerah","berawan","badai","petir","angin","salju","hail","kabut","embun","panas","dingin","banjir","gempa","tsunami","tornado","angin topan","badai salju","kekeringan","gelombang panas","mendung","gerimis","hujan es","pelangi","awan","matahari","angin kencang","musim hujan","musim kemarau","hujan deras","panas terik","udara sejuk"},
    emotions = {"senang","sedih","marah","takut","benci","cinta","harapan","kecewa","malu","bersalah","iri","cemburu","sombong","rendah hati","percaya diri","cemas","tenang","gugup","terkejut","jijik","bangga","kasihan","empati","rindu","bosan","lelah","bahagia","gelisah","lega","sensitif","grogi","frustrasi","damai"},
    robloxgames = {"brookhaven","adopt me","pet simulator","blox fruits","king legacy","demon piece","arsenal","phantom forces","murder mystery","doodle world","taps simulator","sword simulator","obby","tower of hell","meepcity","jailbreak","mad city","bedwars","egg hunt","speed run","natural disaster","tycoon","simulator","anime fighting","grow a garden","steal a brainrot","fisch","99 nights in the forest"},
    hairstyles = {"ponytail","bun","braid","bob","curls","straight","buzz cut","fade","undercut","pixie","mohawk","dreadlocks","cornrows","french braid","pigtails","bangs","layers","wavy","bald","slick back","side part","long hair","short hair","curly","wig","kuncit","sanggul","kepang","urai","rambut keriting","rambut lurus","jambul","poni"},
    thingsglow = {"lampu","matahari","bintang","bulan","api","lilin","senter","neon","led","layar","monitor","tv","lampu jalan","kembang api","kunang kunang","pelangi","lampu senter","lampu depan","lampu belakang","lampu rumah","lampu meja","lampu tidur","lampu sorot","layar hp","monitor komputer","mercusuar","obor","flare","bohlam"},
    thingscold = {"es","salju","air dingin","kulkas","freezer","es krim","es batu","dingin","musim dingin","gunung es","glasier","hujan es","embun","udara dingin","minuman dingin","soda","angin dingin","ice pack","selimut","topi","sarung tangan","air es","es teh","es kopi","kipas","ac","hail","frost","pendingin"},
    thingshot = {"api","panas","matahari","kompor","oven","air panas","teh panas","kopi panas","sup panas","magma","lava","gunung api","bara","pembakar","setrika","solder","kettle","teko","panci","wajan","suhu tinggi","api unggun","perapian","boiler","pemanas","microwave","panggang","rebus","goreng","bakaran","bara api"},
    grow = {"pohon","tanaman","bunga","rumput","biji","akar","tunas","daun","buah","sayur","jamur","lumut","tanaman hias","kaktus","padi","gandum","jagung","kedelai","kopi","teh","anggur","apel","mangga","pertumbuhan","bayi","anak","dewasa","remaja","tumbuh","berkembang","menetas","berbunga","berbuah","berkecambah","benih","sprout","seed","root","leaf","flower","fruit","tree","plant","growth","baby","child","adult"},
    airport = {"pesawat","bandara","terminal","runway","landasan","bagasi","koper","tiket","paspor","boarding pass","petugas","pilot","pramugari","menara","radar","kargo","mesin","sayap","helm","kursi","sabuk pengaman","pesawat jet","helikopter","gerbang","lounge","check in","security","x ray","taksi","bus","kereta","monorail"},
    space = {"bumi","bulan","matahari","mars","venus","merkurius","jupiter","saturnus","uranus","neptunus","pluto","bintang","galaksi","nebula","asteroid","komet","meteor","lubang hitam","satelit","roket","astronaut","stasiun luar angkasa","teleskop","orbit","gravitasi","cahaya","exoplanet","supernova","pulsar","kuasar","planet","kosmik","ruang angkasa","antariksa"},
    mall = {"toko","department store","food court","bioskop","eskalator","lift","tangga","toilet","parkiran","security","kasir","etalase","rak","keranjang belanja","diskon","sale","brand","butik","kafe","restoran","kios","stan","mainan","pakaian","sepatu","kosmetik","elektronik","buku","apotek","mal","pusat perbelanjaan","promo","garasi","escalator"},
    beach = {"pasir","laut","ombak","pantai","kelapa","payung","kursi pantai","handuk","bikini","kacamata hitam","kerang","kepiting","bintang laut","ikan","perahu","kapal","layar","selancar","papan selancar","voli pantai","matahari terbenam","es krim","minuman","istana pasir","terumbu","garam","angin laut","sinar matahari","koral","pantai pasir"},
    partythings = {"balon","kue","hadiah","lilin","kembang api","musik","speaker","lampu","dansa","kostum","topi pesta","serpihan kertas","streamer","meja","kursi","makanan","minuman","gelas","piring","sendok","garpu","undangan","dekorasi","foto","kamera","ulang tahun","perayaan","pesta","kado","confetti","disco","dj","tari","nyanyi","karaoke"},
    restaurant = {"meja","kursi","menu","pelayan","kasir","koki","dapur","sendok","garpu","piring","gelas","serbet","lilin","musik","reservasi","pesanan","tagihan","makanan","minuman","steak","pizza","pasta","salad","sup","dessert","kopi","teh","air","es","prasmanan","restoran","warung","kafe","gerobak","food court","take away","delivery"},
    house = {"pintu","jendela","dapur","kamar tidur","kamar mandi","ruang tamu","ruang keluarga","halaman","garasi","atap","lantai","dinding","tangga","lemari","meja","kursi","sofa","tempat tidur","bantal","selimut","karpet","lampu","kipas","ac","tv","kompor","kulkas","wastafel","cermin","kunci","gembok","toilet","rumah","wc","teras","balkon","gudang","pagar"},
    summer = {"matahari","panas","liburan","pantai","es krim","kipas","ac","kacamata hitam","topi","bikini","pakaian renang","sandal","payung","minuman dingin","air","kolam renang","selancar","berenang","kemah","piknik","barbeque","buah","semangka","mangga","musim panas","sinar matahari","cuaca panas","sunscreen","lotion","keringat","wisata"},
    holidays = {"lebaran","natal","tahun baru","imlek","nyepi","vesak","idul adha","idul fitri","hari kemerdekaan","halloween","thanksgiving","paskah","valentine","hari ibu","hari ayah","hari anak","ulang tahun","perayaan","kembang api","dekorasi","hadiah","kue","makanan","doa","keluarga","liburan","perjalanan","mudik","festival","karnaval","parade"},
    backpack = {"buku","pensil","pulpen","penggaris","penghapus","rautan","notebook","map","folder","binder","stiker","botol minum","tumbler","kotak pensil","dompet","kunci","hp","charger","headphone","cangkir","sendok","tissue","handuk","payung","jaket","topi","mainan","bola","kamera","laptop","tablet","tas","ransel","saku","resleting","tali","gantungan kunci","kartu","spidol"},
    minecraftitems = {"pickaxe","axe","shovel","hoe","sword","bow","arrow","dirt","stone","wood","cobblestone","diamond","iron","gold","emerald","redstone","torch","chest","furnace","crafting table","bed","bucket","water bucket","lava bucket","bread","apple","cooked chicken","potion","enchanted book","armor","helmet","shield","ender pearl","obsidian","netherite","blaze rod","bone","string","feather","leather","coal","stick","flint","sand","gravel"},
    fish = {"salmon","tuna","cod","haddock","halibut","trout","bass","catfish","carp","piranha","barracuda","snapper","grouper","eel","stingray","seahorse","goldfish","guppy","betta","discus","oscar","pleco","loach","goby","wrasse","parrotfish","lionfish","mahi mahi","marlin","mackerel","sardine","ikan","hiu","paus","lumba lumba","gurita","cumi","kepiting","udang","mujair","nila","koi","mas","lele","patin","bawal","tenggiri"},
    cartooncharacters = {"homer","bart","marge","lisa","spongebob","patrick","squidward","mr krabs","tom","jerry","bugs bunny","daffy duck","mickey mouse","donald duck","goofy","scooby doo","shaggy","velma","daphne","fred","peppa pig","george","dora","shrek","donkey","pooh","piglet","tigger","hello kitty","pikachu","simpsons","family guy","south park","avatar","adventure time","gravity falls"},
    gamecharacters = {"mario","luigi","peach","bowser","toad","yoshi","sonic","tails","knuckles","eggman","link","zelda","ganon","kirby","pikachu","charizard","bulbasaur","squirtle","goku","luffy","naruto","master chief","lara croft","kratos","geralt","dante","samus","pac man","steve","alex","crewmate","impostor","jett","sova","phoenix","sage"},
    cartoonstv = {"spongebob","simpsons","family guy","south park","avatar","korra","adventure time","regular show","gravity falls","stranger things","breaking bad","friends","seinfeld","the office","tom and jerry","mickey mouse","peppa pig","doraemon","naruto","one piece","dragon ball","powerpuff girls","scooby doo","looney tunes","shrek","frozen","moana","totoro","spirited away","johnny bravo"},
    indoor = {"membaca","menulis","menggambar","melukis","bermain game","menonton tv","memasak","menyanyi","menari","yoga","senam","tidur","belajar","bekerja","bersih bersih","menyapu","mengepel","mencuci","menyetrika","menjahit","bermain piano","bermain gitar","board game","catur","kartu","teka teki","puzzle","lego","menonton film","mendengar musik","berdoa","beristirahat","merapikan kamar"},
    outdoor = {"berlari","bersepeda","berjalan","mendaki","kemah","berenang","surfing","ski","snowboard","skateboard","memancing","berburu","piknik","hiking","camping","sepak bola","basket","tenis","voli","rugby","golf","kriket","skate","trampoline","layangan","fotografi","mengamati burung","berkebun","memotong rumput","berjemur","bermain di taman","naik perahu","kayak","paragliding","paintball"},
    superpowers = {"terbang","kekuatan super","kelincahan","regenerasi","telepati","telekinesis","teleport","invisibilitas","kebal peluru","bernapas di air","api","es","petir","angin","air","bumi","cahaya","bayangan","ramal","waktu","ruang","duplikasi","mengubah ukuran","indra tajam","penyembuhan","sihir","energi","laser","magnet","gravitasi","suara","listrik","panas","dingin","kekuatan","ketahanan","kecepatan"},
    fictionalcreatures = {"naga","phoenix","griffin","unicorn","pegasus","centaur","mermaid","siren","cyclops","minotaur","medusa","gorgon","zombie","vampire","werewolf","mummy","frankenstein","hantu","peri","elf","dwarf","orc","goblin","troll","raksasa","kraken","leviathan","chimaera","basilisk","wyvern","hydra","cerberus","sphinx","demon","angel","ghost","alien","monster","kaiju","godzilla","king kong"},
    mammals = {"manusia","kucing","anjing","sapi","kambing","domba","babi","kuda","gajah","singa","harimau","beruang","panda","koala","kangaroo","kera","gorila","lumba lumba","paus","kelelawar","rubah","serigala","kelinci","tikus","tupai","berang berang","capybara","kuda nil","badak","jerapah","zebra","rusa","moose","tapir","sloth","otter","seal","walrus","human","dog","cat","cow","goat","sheep","pig","horse","elephant","lion","tiger","bear","wolf","fox","rabbit","deer","camel","llama","bat","monkey","ape","whale","dolphin"},
    brands = {"nike","adidas","puma","reebok","under armour","levis","gucci","louis vuitton","chanel","hermes","prada","versace","dior","balenciaga","supreme","stussy","vans","converse","timberland","dr martens","crocs","apple","samsung","sony","lg","asus","lenovo","hp","dell","coca cola","pepsi","mcdonalds","kfc","starbucks","xiaomi","oppo","vivo","oneplus","google","microsoft","amazon","whatsapp","instagram","youtube","spotify","netflix"},
    boysnames = {"andi","budi","rudi","agus","bambang","joko","slamet","ali","mohammad","hasan","husen","ibrahim","arif","rizky","dimas","raka","adit","dika","farhan","fajar","galih","hendra","irawan","bagas","bima","yusuf","abdul","rahman","salman","ilham","bayu","eka","rangga","daniel","samuel","david","paulus","yohanes"},
    girlsnames = {"siti","aminah","fatimah","maya","sari","dewi","ratna","kartika","putri","ayu","nadia","rina","susi","lina","mira","wulan","sinta","puspita","indah","halimah","khadijah","aisyah","zahra","salma","dinda","nadine","citra","gita","mega","tika","uma","sri"},
    superheroes = {"superman","batman","spiderman","iron man","captain america","thor","hulk","black panther","doctor strange","ant man","wonder woman","aquaman","the flash","green lantern","deadpool","wolverine","venom","scarlet witch","black widow","hawkeye","loki","thanos","joker","lex luthor","doctor octopus","green goblin","magneto","storm","cyclops","jean grey","rogue","gambit","nightcrawler","colossus","beast","bishop","cable"},
    chores = {"menyapu","mengepel","mencuci piring","mencuci baju","menyetrika","memasak","membersihkan kamar","merapikan tempat tidur","membuang sampah","menyiram tanaman","mencuci mobil","menyedot debu","menggosok lantai","mencuci jendela","memotong rumput","mengurus anak","berbelanja","menyiapkan makan","mencuci tangan","membereskan meja","sapu","pel","lap","ember","sikat","sponge","deterjen","sampo","sabun"},
    gemsmetals = {"emas","perak","platinum","berlian","ruby","zamrud","safir","mutiara","amethyst","topaz","garnet","aquamarine","opal","turquoise","jade","onyx","obsidian","tembaga","besi","aluminium","seng","timah","nikel","krom","perunggu","kuningan","merkuri","uranium","titanium","gold","silver","diamond","emerald","pearl","iron","steel","copper","brass","bronze","zinc","lead"},
    icecream = {"vanilla","coklat","stroberi","matcha","mint","karamel","madu","pisang","mangga","alpukat","kelapa","kopi","teh","keju","kacang","almond","pistachio","cookies","oreo","brownies","cheesecake","tart","lemon","dark chocolate","chocolate","strawberry","banana","taro","durian","sundae","cone","sorbet","gelato"},
    reptiles = {"ular","kadal","buaya","aligator","kura kura","penyu","tokek","chameleon","iguana","monitor","gecko","skink","boa","python","cobra","viper","mamba","rattlesnake","anaconda","komodo","snake","lizard","crocodile","turtle","tortoise","frilled lizard","bearded dragon","leopard gecko"},
    fastfood = {"burger","fries","pizza","hotdog","fried chicken","sandwich","taco","burrito","nugget","onion ring","milkshake","soda","coffee","donut","pastry","kebab","falafel","sushi","ramen","instant noodle","popcorn","nachos","chips","ice cream","cake","muffin","croissant","mcdonalds","kfc","burger king","subway","pizza hut","jollibee","ayam goreng","kentang goreng","es teh","kopi"},
    videogames = {"minecraft","roblox","among us","fortnite","valorant","cs2","call of duty","pubg","free fire","mobile legends","genshin impact","arena of valor","brawl stars","clash of clans","clash royale","candy crush","subway surfers","temple run","hill climb racing","flappy bird","super mario","sonic","pokemon","zelda","gta","fifa","nba 2k","need for speed","league of legends","dota 2","overwatch","apex legends","rust","terraria","stardew valley","animal crossing","the sims","portal","doom"},
    apps = {"whatsapp","instagram","facebook","tiktok","youtube","twitter","telegram","discord","spotify","netflix","gmail","chrome","safari","firefox","maps","shopee","tokopedia","gojek","grab","line","wechat","snapchat","reddit","github","zoom","teams","notion","canva","capcut","pinterest","linkedin","threads","messenger","skype","opera","brave","edge","dropbox","drive","photos","calendar","clock","camera","music","notes","calculator","translate"},
    languages = {"indonesia","inggris","jepang","china","korea","perancis","jerman","spanyol","italia","arab","rusia","portugal","belanda","thailand","vietnam","malay","sanskerta","latin","yunani","hindi","turki","polandia","swedia","jawa","sunda","bugis","aceh","minang","english","japanese","chinese","korean","french","german","spanish","italian","arabic","russian","portuguese","dutch","thai","vietnamese","mandarin","cantonese"},
    buildings = {"rumah","gedung","sekolah","rumah sakit","mall","pasar","kantor","pabrik","gudang","gereja","masjid","kuil","perpustakaan","stadion","bandara","stasiun","terminal","hotel","restoran","kafe","bioskop","museum","galeri","menara","jembatan","pencakar langit","istana","kastil","benteng","monas","eiffel","apartemen","villa","toko","kios","ruko","kantor polisi","kantor pos","bank","garasi","swalayan","plaza","taman","zoo","kebun binatang"},
    kitchen = {"kompor","panci","wajan","sendok","garpu","pisau","talenan","piring","gelas","cangkir","teko","kulkas","microwave","oven","blender","mixer","toaster","rice cooker","dispenser","wastafel","lemari","rak","spons","lap","serok","saringan","ulekan","cobek","spatula","penjepit","gelas ukur","timbangan","tempat sampah","tisu","aluminium foil","tupperware","tea pot","coffee maker","kettle","grill","air fryer","slow cooker","steamer","kuali","baskom","nampan","sendok teh","sendok makan"},
    bathroom = {"sabun","sikat gigi","pasta gigi","handuk","shower","bak mandi","kloset","wastafel","cermin","sampo","kondisioner","odol","tisu","kertas toilet","ember","sapu","lantai","keramik","pintu","tirai","rak","sabun cuci tangan","deodoran","sisir","gunting kuku","air","kamar mandi","toilet","wc","bathtub","toilet brush","lulur","lotion","hair dryer","baju ganti","jubah mandi","keset","ventilasi","lampu","kipas","ac","gantungan handuk","tempat sabun","gelas kumur"},
    expensive = {"mobil mewah","jet","yacht","rumah mewah","jam tangan","perhiasan","emas","berlian","platinum","lukisan","patung","pesawat","helikopter","kapal pesiar","mata uang","saham","kripto","bitcoin","tanah","gedung","koleksi","ferrari","lamborghini","rolls royce","rolex","iphone","kamera mahal","piano","mansion","penthouse","apartemen mewah","cincin berlian","kalung mutiara","antik","seni","mobil klasik","motor mahal","jet privat","trophy","emas batangan","perak","watch"},
    natureplaces = {"gunung","sungai","danau","laut","pantai","hutan","gua","air terjun","gunung api","lembah","padang pasir","hutan hujan","rawa","savana","tundra","glasier","tebing","bukit","pulau","kanal","air panas","mangrove","taman nasional","hutan pinus","hutan bambu","gunung es","bukit pasir","oasis","delta","muara","teluk","selat","semenanjung","dataran tinggi","canyon","waterfall","cave","desert","forest","island","lake","river","mountain","beach","taman","kebun raya"},
    thingssharp = {"pisau","gunting","jarum","paku","silet","pedang","kapak","tombak","panah","taji","duri","kaca pecah","gunting kuku","obeng","pahat","gergaji","bor","kuku","taring","cakar","gigi","ujung pensil","penggaris","tanduk","cangkul","sekop","parang","keris","belati","katana","busur","jarum jahit","pin","klip","kawat","kawat duri","pisau cukur","pemotong kertas","gunting kain","skalpel","tulang","logam tajam"},
    pairs = {"sepatu","kaos kaki","sarung tangan","anting","mata","telinga","tangan","kaki","celana","bra","kacamata","gunting","suami istri","kembar","kunci gembok","payung","sendok garpu","pasangan hidup","teman","duo","pasangan sepatu","pasangan kacamata","pasangan anting","pasangan celana","pasangan kaos kaki","pasangan sarung tangan","pasangan mata","pasangan telinga","pasangan tangan","pasangan kaki","pasangan kunci","pasangan gembok","pasangan baju","pasangan bantal","pasangan kursi","pasangan meja","pasangan cangkir","pasangan gelas","pasangan piring","pasangan sendok","pasangan garpu"},
    thingsspin = {"kipas","baling baling","roda","gasing","piringan hitam","cd","harddisk","turbin","kincir air","kincir angin","propeller","rotor helikopter","mesin cuci","pengering","mixer","blender","jarum jam","kompas","cakram","vinyl","tape","kaset","roda mobil","roda sepeda","roda gerobak","kincir","spinner","fidget spinner","carousel","korsel","perputaran","putaran","spin","rotasi","orbit","matahari","bumi","planet","galaksi","pulsar"},
    thingsround = {"bola","roda","cincin","gelas","piring","koin","tombol","mata uang","apel","jeruk","semangka","melon","bola basket","bola sepak","tenis","dadu","jam","cakram","donat","pizza","lingkaran","bulan","matahari","planet","bola voli","bola baseball","bola golf","bola bowling","bola handball","bola rugby","bola kriket","balon","bubble","gelembung","kancing","mangkuk","nampan","cincin kawin","ban","tayar","tromol","drum","silinder","tabung","batang","tong","ember","pot","panci","wajan"}
}

local ALIAS = {
    ["alat musik"]="instruments", ["musik"]="music", ["instrumen"]="instruments",
    ["aplikasi"]="apps", ["software"]="apps",
    ["bagian tubuh"]="body", ["tubuh manusia"]="body", ["tubuh"]="body",
    ["bahasa"]="languages", ["bahasa dunia"]="languages",
    ["bangunan dan tempat"]="buildings", ["bangunan"]="buildings", ["tempat"]="buildings",
    ["barang di dapur"]="kitchen", ["dapur"]="kitchen", ["alat dapur"]="kitchen",
    ["barang di kamar mandi"]="bathroom", ["kamar mandi"]="bathroom",
    ["barang elektronik"]="electronics", ["elektronik"]="electronics",
    ["barang mahal"]="expensive", ["mahal"]="expensive",
    ["benda di alam"]="natureplaces", ["alam"]="natureplaces",
    ["benda tajam"]="thingssharp", ["tajam"]="thingssharp",
    ["benda yang berpasangan"]="pairs", ["berpasangan"]="pairs",
    ["benda yang berputar"]="thingsspin", ["berputar"]="thingsspin",
    ["benda yang bisa dilempar"]="throwable", ["benda dilempar"]="throwable",
    ["benda yang bulat"]="thingsround", ["bulat"]="thingsround",
    ["buah dan sayuran"]="fruitsveg", ["buah sayur"]="fruitsveg",
    ["bunga dan tanaman"]="plants", ["bunga"]="plants", ["tanaman"]="plants",
    ["burung"]="birds", ["camilan"]="snacks", ["jajanan"]="snacks", ["makanan ringan"]="snacks",
    ["cuaca dan bencana"]="weather", ["cuaca"]="weather", ["bencana"]="weather",
    ["emosi"]="emotions", ["perasaan"]="emotions",
    ["film"]="movies", ["game roblox"]="robloxgames",
    ["gaya rambut"]="hairstyles", ["rambut"]="hairstyles",
    ["hal yang bisa menyala"]="thingsglow", ["menyala"]="thingsglow",
    ["hal yang bisa terbang"]="fly", ["bisa terbang"]="fly",
    ["hal yang dingin"]="thingscold", ["dingin"]="thingscold",
    ["hal yang panas"]="thingshot", ["panas"]="thingshot",
    ["hal yang tumbuh"]="grow", ["tumbuh"]="grow",
    ["hal-hal berwarna biru"]="blue", ["berwarna biru"]="blue",
    ["hal-hal berwarna hijau"]="green", ["berwarna hijau"]="green",
    ["hal-hal berwarna merah"]="red", ["berwarna merah"]="red",
    ["hal-hal di bandara"]="airport", ["bandara"]="airport",
    ["hal-hal di laut"]="sea", ["di laut"]="sea", ["makhluk laut"]="sea",
    ["hal-hal di luar angkasa"]="space", ["luar angkasa"]="space",
    ["hal-hal di mal"]="mall", ["di mal"]="mall",
    ["hal-hal di pantai"]="beach", ["di pantai"]="beach",
    ["hal-hal di pesta"]="partythings", ["di pesta"]="partythings",
    ["hal-hal di peternakan"]="farm", ["di peternakan"]="farm",
    ["hal-hal di restoran"]="restaurant", ["di restoran"]="restaurant",
    ["hal-hal di rumah"]="house", ["di rumah"]="house",
    ["hal-hal di rumah sakit"]="hospital", ["rumah sakit"]="hospital",
    ["hal-hal musim panas"]="summer", ["musim panas"]="summer",
    ["hari raya dan perayaan"]="holidays", ["perayaan"]="holidays",
    ["hewan"]="animals", ["binatang"]="animals",
    ["ibu kota negara"]="capitals", ["ibu kota"]="capitals",
    ["isi tas ransel"]="backpack", ["ransel"]="backpack",
    ["item minecraft"]="minecraftitems", ["minecraft"]="minecraftitems",
    ["jenis ikan"]="fish", ["ikan"]="fish",
    ["jenis pakaian"]="clothing", ["pakaian"]="clothing", ["baju"]="clothing",
    ["karakter anime"]="animecharacters", ["tokoh anime"]="animecharacters",
    ["karakter kartun"]="cartooncharacters", ["tokoh kartun"]="cartooncharacters",
    ["karakter video game"]="gamecharacters", ["tokoh game"]="gamecharacters",
    ["kartun dan acara tv"]="cartoonstv", ["kartun"]="cartoonstv",
    ["kegiatan di dalam ruangan"]="indoor", ["di dalam ruangan"]="indoor",
    ["kegiatan di luar ruangan"]="outdoor", ["di luar ruangan"]="outdoor",
    ["kekuatan super"]="superpowers", ["kekuatan"]="superpowers",
    ["kendaraan"]="cars", ["mobil"]="cars", ["vehicle"]="cars",
    ["makanan"]="snacks", ["makanan penutup"]="desserts", ["dessert"]="desserts",
    ["makhluk fiksi"]="fictionalcreatures", ["makhluk"]="fictionalcreatures",
    ["mamalia"]="mammals",
    ["merek"]="brands", ["merek mobil"]="carbrands", ["merk mobil"]="carbrands",
    ["minuman"]="drinks",
    ["nama anak laki-laki"]="boysnames", ["nama laki laki"]="boysnames",
    ["nama anak perempuan"]="girlsnames", ["nama perempuan"]="girlsnames",
    ["negara"]="countries", ["negara negara"]="countries",
    ["olahraga"]="sports", ["sukan"]="sports",
    ["pahlawan super dan penjahat"]="superheroes", ["pahlawan super"]="superheroes", ["superhero"]="superheroes",
    ["pekerjaan"]="jobs", ["profesi"]="jobs",
    ["pekerjaan rumah"]="chores", ["kerja rumah"]="chores",
    ["peralatan olahraga"]="sportsequipment", ["alat olahraga"]="sportsequipment",
    ["perlengkapan sekolah"]="school", ["alat sekolah"]="school",
    ["permata, batu, dan logam"]="gemsmetals", ["permata"]="gemsmetals", ["logam"]="gemsmetals",
    ["rasa es krim"]="icecream", ["es krim"]="icecream",
    ["reptil"]="reptiles",
    ["restoran cepat saji"]="fastfood", ["cepat saji"]="fastfood",
    ["rutinitas pagi"]="morning", ["kegiatan pagi"]="morning",
    ["senjata"]="weapons",
    ["serangga"]="insects",
    ["video game"]="videogames", ["game"]="videogames",
    ["warna"]="colors", ["warna warni"]="colors",
    ["alat transportasi"]="transportation", ["transportasi"]="transportation", ["kendaraan umum"]="transportation",
    ["reptil"]="reptiles2", ["binatang reptil"]="reptiles2",
    ["makhluk laut"]="ocean2", ["kehidupan laut"]="ocean2", ["hal-hal di laut"]="ocean2",
    ["makanan manis"]="sweets", ["permen"]="sweets", ["dessert"]="sweets",
    ["alat sekolah"]="school2", ["perlengkapan sekolah"]="school2", ["benda di sekolah"]="school2",
    ["minuman"]="drinks2", ["jenis minuman"]="drinks2",
    ["peralatan rumah tangga"]="appliances", ["alat rumah tangga"]="appliances", ["perabotan"]="appliances",
    ["alat tulis"]="stationery", ["benda alat tulis"]="stationery",
    ["bagian tubuh"]="body2", ["tubuh"]="body2",
    ["permata dan logam"]="gems2", ["permata, batu, dan logam"]="gems2", ["logam"]="gems2",
    ["cuaca dan bencana"]="weather2", ["cuaca"]="weather2", ["bencana alam"]="weather2",
    ["perasaan"]="emotions2", ["emosi"]="emotions2",
    ["jenis burung"]="birds2", ["burung"]="birds2",
    ["hewan"]="animals_extra", ["binatang"]="animals_extra", ["jenis hewan"]="animals_extra",
    ["jenis olahraga"]="sports_extra", ["olahraga"]="sports_extra",
    ["jenis makanan"]="food_extra", ["makanan"]="food_extra", ["masakan"]="food_extra",
    ["tempat dan bangunan"]="city_places", ["bangunan dan tempat"]="city_places", ["tempat umum"]="city_places",
    ["benda-benda"]="misc_objects", ["barang-barang"]="misc_objects", ["benda di rumah"]="misc_objects",
    ["makhluk fiksi"]="fantasy", ["karakter fiksi"]="fantasy", ["monster"]="fantasy",
    ["musim dingin"]="winter", ["hal-hal musim dingin"]="winter", ["dingin"]="winter",
    ["musim panas"]="summer2", ["hal-hal musim panas"]="summer2",
    ["alat musik"]="music2", ["musik"]="music2",
    ["game roblox"]="game_roblox", ["game di roblox"]="game_roblox",
    ["nama anak laki-laki"]="names_boys", ["nama laki laki"]="names_boys",
    ["nama anak perempuan"]="names_girls", ["nama perempuan"]="names_girls",
    ["pahlawan super dan penjahat"]="superhero2", ["pahlawan super"]="superhero2", ["superhero"]="superhero2",
    ["pekerjaan rumah"]="chores2", ["kerja rumah"]="chores2",
    ["barang mahal"]="expensive2", ["mahal"]="expensive2",
    ["hal-hal di pantai"]="beach2", ["di pantai"]="beach2",
    ["barang di dapur"]="kitchen2", ["alat dapur"]="kitchen2",
    ["barang di kamar mandi"]="bathroom2", ["kamar mandi"]="bathroom2",
    ["benda yang berisik"]="noisy", ["berisik"]="noisy", ["benda berisik"]="noisy",
    ["hal yang berisik"]="noisy", ["suara keras"]="noisy", ["benda bersuara"]="noisy"
}

-- ============================================================
-- EXPANSION: kategori tambahan + jawaban tambahan
-- ============================================================
local EXTRA = {
    transportation = {"mobil","motor","bus","truk","kereta","pesawat","kapal","perahu","sepeda","skuter",
        "taksi","ojek","bethor","helikopter","subway","metro","tram","ferry","kano","kayak","paragliding",
        "hot air balloon","monorail","shuttle","ambulans","pemadam","polisi","truk sampah","trailer",
        "gerobak","andong","bemo","bajaj","tuktuk","speedboat","yacht","kargo","kontainer","forklift"},
    reptiles2 = {"ular","kadal","buaya","aligator","kura kura","penyu","tokek","chameleon","iguana",
        "komodo","monitor","skink","gecko","boa","python","cobra","viper","mamba","rattlesnake",
        "anaconda","taipan","adder","asp","boomslang","fer-de-lance","hognose","milk snake","rat snake",
        "gopher snake","king snake","coral snake","sea snake","flying snake","iguanodon","trex","dinosaur"},
    ocean2 = {"laut","samudra","ikan","hiu","paus","dolphin","lumba lumba","gurita","cumi","kepiting",
        "udang","lobster","ubur ubur","kuda laut","bintang laut","bulu babi","anemon","karang","sponge",
        "salmon","tuna","todak","cakalang","bawal","tenggiri","mujair","nila","lele","patin","koi","mas",
        "mutiara","terumbu","garam","ombak","pasir","kapal","perahu","pelampung","jangkar","mercu suar"},
    sweets = {"permen","coklat","kue","donat","es krim","pudding","brownie","cookie","pie","tart",
        "muffin","cupcake","waffle","pancake","marshmallow","lollipop","candy","chocolate","toffee",
        "fudge","caramel","gummy","jelly","halva","baklava","tiramisu","cheesecake","macaron","gelato",
        "sorbet","popsicle","es loli","es teler","es campur","cendol","tape","klepon","serabi","getuk"},
    school2 = {"pensil","pulpen","buku","notebook","penggaris","penghapus","rautan","spidol","map",
        "folder","binder","stiker","tas","ransel","kotak pensil","botol minum","tumbler","laptop",
        "komputer","meja","kursi","papan tulis","kapur","proyektor","kompas","jangka","mistar","timbangan",
        "microscope","telescope","prakarya","alat musik","seragam","dasi","nametag","absen","rapor",
        "PR","ujian","pelajaran","guru","murid","kepala sekolah","perpustakaan","lab","osn","ekskul"},
    drinks2 = {"air","jus","soda","kopi","teh","susu","es teh","es kopi","teh tarik","kopi susu",
        "air kelapa","minuman energi","smoothie","milkshake","lemonade","coklat panas","sirup","bobor",
        "bandung","orka","jamaica","tamarindo","chai","matcha latte","espresso","latte","cappuccino",
        "americano","mocha","flat white","cold brew","espresso martini","mojito","sangria","cider",
        "bir","wine","sake","soju","tequila","vodka","gin","rum","whiskey","brandy","cocktail"},
    appliances = {"kulkas","mesin cuci","kompor","microwave","oven","blender","mixer","toaster",
        "rice cooker","dispenser","setrika","vacuum","kettle","teko","kipas","ac","tv","lampu",
        "charger","laptop","komputer","printer","kamera","radio","speaker","headphone","hp","tablet",
        "game console","drone","robot","smartwatch","kulkas","freezer","water heater","pemanas",
        "humidifier","air purifier","mesin jahit","mesin cukur","hair dryer","power bank","wifi router"},
    stationery = {"pensil","pulpen","spidol","highlight","penghapus","rautan","penggaris","gunting",
        "kertas","kertas lipat","origami","amplop","perangko","stiker","buku","notes","planner",
        "kalender","folder","map","binder","klip","不稳定","tali","karet","lem","selotip","double tape",
        "kotak pensil","tas","dompet","kartu nama","stempel","tinta"," printer","kalkulator","kompas"},
    body2 = {"kepala","rambut","wajah","mata","telinga","hidung","mulut","bibir","gigi","lidah",
        "rahang","dagu","pipi","dahi","alis","bulu mata","leher","tenggorokan","bahu","lengan",
        "siku","pergelangan","tangan","jari","ibu jari","kuku","telapak","dada","punggung",
        "tulang belakang","perut","pinggang","pinggul","paha","lutut","betis","kaki","jari kaki",
        "tumit","kulit","tulang","otot","darah","jantung","otak","paru paru","hati","ginjal",
        "lambung","kandung kemih","pankreas","limpa","saraf","urat","arteri","sendi","tendon",
        "ligamen","tulang rawan","iga","tengkorak","panggul","tulang paha","tulang kering",
        "tempurung lutut","tulang dada","klavikula","skapula","tulang ekor","tulang pinggul"},
    gems2 = {"emas","perak","platinum","berlian","ruby","sapphire","emerald","mutiara","amethyst",
        "topaz","garnet","aquamarine","opal","turquoise","jade","onyx","obsidian","tembaga","besi",
        "aluminium","seng","timah","nikel","krom","perunggu","kuningan","merkuri","uranium",
        "titanium","batu permata","batu mulia","intan","zamrud","batu akik","batu cincin","liontin",
        "kalung","gelang","cincin","anting","brooch","mahkota","trophy","medali","koin","emas batangan"},
    weather2 = {"hujan","cerah","berawan","badai","petir","angin","salju","hail","kabut","embun",
        "panas","dingin","banjir","gempa","tsunami","tornado","hurricane","badai salju","kekeringan",
        "gelombang panas","mendung","gerimis","hujan es","pelangi","awan","matahari","angin kencang",
        "musim hujan","musim kemarau","hujan deras","panas terik","udara sejuk","angin topan",
        "smog","asap","debu","kabut asap","cuaca ekstrem","suhu","tekanan udara","kelembapan","angin mata"},
    emotions2 = {"senang","sedih","marah","takut","benci","cinta","harapan","kecewa","malu","bersalah",
        "iri","cemburu","sombong","rendah hati","percaya diri","cemas","tenang","gugup","terkejut",
        "jijik","bangga","kasihan","empati","rindu","bosan","lelah","bahagia","gelisah","lega",
        "sensitif","grogi","frustrasi","damai","gembira","susa hati","duka","nestapa","haru",
        "terharu","syukur","sabar","tabah","optimis","pesimis","netral","acuh","peduli","sayang"},
    birds2 = {"elang","burung hantu","merpati","kutilang","pipit","gagak","raven","bebek","angsa",
        "ayam","kalkun","merak","flamingo","penguin","ostrich","burung unta","kolibri","camar",
        "pelikan","toucan","parrot","kakaktua","lovebird","cockatiel","finch","canary","jay",
        "magpie","robin","wren","swan","goose","hen","rooster","chick","eagle","hawk","falcon",
        "owl","vulture","condor","heron","egret","ibis","stork","crane","peacock","dove","pigeon"},
    animals_extra = {"singa","harimau","gajah","jerapah","zebra","kuda nil","badak","kangaroo","koala",
        "panda","sloth","capybara","otter","tupai","rakun","skunk","hedgehog","porcupine","anteater",
        "armadillo","pangolin","tapir","okapi","oryx","gazelle","impala","kudu","gnu","bison","banteng",
        "kerbau","sapi","kambing","domba","babi","anjing","kucing","kelinci","tikus","hamster",
        "marmot","vole","shrew","mole","lemur","baboon","macaque","mandrill","chimp","gorila",
        "orangutan","mickey","dog","cat","lion","tiger","bear","wolf","fox","horse","cow","pig"},
    sports_extra = {"sepak bola","basket","tenis","bulutangkis","voli","renang","lari","bersepeda",
        "tinju","gulat","hoki","golf","rugby","kriket","ski","selancar","senam","panahan","karate",
        "taekwondo","judo","billiard","catur","dama","bowling","futsal","minisoccer","softball",
        "baseball"," Ultimate frisbee","frisbee"," skateboard","skate","papan selancar","layangan",
        "paragliding","panjat tebing","pendakian","camping","kemah","piknik","jogging","senam pagi",
        "aerobik","zumba","yoga","pilates","crossfit","angkat berat","push up","sit up","lompat tali"},
    food_extra = {"nasi","mi","pasta","roti","sagu","tape","ketupat","lontong","bakso","soto","rendang",
        "gudeg","pempek","siomay","dimsum","bakpao","martabak","serabi","klepon","getuk","tape",
        "nasi goreng","mi goreng","mi rebus","soto ayam","sate","ayam bakar","ayam goreng","steak",
        "pizza","burger","hotdog","sandwich","taco","burrito","sushi","ramen","dimsum","dim sum",
        "salad","sup","soup","gulai","kari","bumbu","sambal","kecap","cuka","lada","garam","gula"},
    city_places = {"pasar","mal","stadium","bandara","stasiun","terminal","pelabuhan",
        "perpustakaan","museum","bioskop","taman","kebun binatang","kolam renang","pantai","gunung",
        "danau","sungai","hutan","gua","air terjun","kastil","istana","menara","jembatan","gedung",
        "kantor","sekolah","rumah sakit","hotel","restoran","kafe","toko","apotek","bank","gereja",
        "masjid","kuil","pabrik","gudang","garasi","halaman","taman bermain","water park","zoo",
        "planetarium","aquarium","galeri seni","balai kota","alun alun","lapangan","taman kota"},
    misc_objects = {"lampu","meja","kursi","pintu","jendela","cermin","jam","kunci","gembok","kain",
        "bantal","selimut","kasur","lemari","rak","laci","kotak","tas","dompet","topi","sepatu",
        "kaos kaki","sarung tangan","payung","tisu","sabun","sampo","odol","sikat gigi","handuk",
        "ember","sapu","pel","alat pel","karpet","lantai","dinding","atap","plafon","tangga",
        "lift","eskalator","tangga","tv","radio","kamera","telepon","hp","komputer","laptop",
        "mouse","keyboard","printer","flashdisk","kabel","baterai","charger","colokan","stop kontak"},
    fantasy = {"naga","phoenix","griffin","unicorn","pegasus","centaur","mermaid","siren","cyclops",
        "minotaur","medusa","gorgon","zombie","vampire","werewolf","mummy","frankenstein","hantu",
        "peri","elf","dwarf","orc","goblin","troll","raksasa","kraken","leviathan","chimaera",
        "basilisk","wyvern","hydra","cerberus","sphinx","demon","angel","ghost","alien","monster",
        "kaiju","godzilla","king kong","superman","batman","wonder woman","iron man","thor","hulk",
        "spiderman","harry potter","voldemort","gandalf","sauron","dumbledore","merlin","loki","odin"},
    winter = {"salju","es","dingin","musim dingin","jaket","mantel","topi","sarung tangan","syal",
        "sepatu bot","ski","snowboard","salju","hujan es","gunung es","glasier","eskimo","igloo",
        "kereta luncur","rudolf","santa","pohon natal","lilin","kembang api","api unggun","teh panas",
        "kopi panas","sup panas","coklat panas","selimut","hangat","pemanas","kompor","oven","perapian",
        "beruang kutub","penguin","anjing husky","rusa","serigala","burung hantu salju"},
    summer2 = {"matahari","panas","liburan","pantai","es krim","kipas","ac","kacamata hitam","topi",
        "bikini","pakaian renang","sandal","payung","minuman dingin","air","kolam renang","selancar",
        "berenang","kemah","piknik","barbeque","buah","semangka","mangga","musim panas","sunscreen",
        "lotion","keringat","wisata","perjalanan","pantai pasir","ombak","kelapa","椰子","hari libur",
        "liburan sekolah","water park","wisma","hotel","resor","taman hiburan","festival","konser"},
    music2 = {"piano","gitar","biola","drum","suling","terompet","saxophone","cello","bass","harpa",
        "organ","akordion","banjo","ukulele","mandolin","klarinet","trombone","tuba","harmonika",
        "xylophone","marimba","simbal","tamborin","gamelan","sitar","lute","keyboard","mikrofon",
        "amplifier","speaker","headphone","angklung","gong","kacapi","gendang","bedug","talempong",
        "lagu","musik","not","nada","melodi","harmoni","ritme","beat","tempo","konser","orkestra",
        "band","paduan suara","penyanyi","musisi","konduktor","gitaris","drummer","pianis","biola"},
    game_roblox = {"brookhaven","adopt me","pet simulator","blox fruits","king legacy","demon piece",
        "arsenal","phantom forces","murder mystery","doodle world","taps simulator","sword simulator",
        "obby","tower of hell","meepcity","jailbreak","mad city","bedwars","egg hunt","speed run",
        "natural disaster","tycoon","simulator","anime fighting","grow a garden","steal a brainrot",
        "fisch","99 nights in the forest","name them all","dress to impress"," Brookhaven RP",
        "fnf","frontlines","dummies vs noobs","rage helix","color or die","speed walls","obby tower"},
    names_boys = {"andi","budi","rudi","agus","bambang","joko","slamet","ali","mohammad","hasan",
        "husen","ibrahim","arif","rizky","dimas","raka","adit","dika","farhan","fajar","galih",
        "hendra","irawan","bagas","bima","yusuf","abdul","rahman","salman","ilham","bayu","eka",
        "rangga","daniel","samuel","david","paulus","yohanes","matius","lukas","markus","johannes",
        "alex","brian","charles","edward","frank","george","henry","ivan","jack","kevin","louis",
        "martin","nathan","oscar","peter","quinn","robert","steven","thomas","ulrich","victor","william"},
    names_girls = {"siti","aminah","fatimah","maya","sari","dewi","ratna","kartika","putri","ayu",
        "nadia","rina","susi","lina","mira","wulan","sinta","puspita","indah","halimah","khadijah",
        "aisyah","zahra","salma","dinda","nadine","citra","gita","mega","tika","uma","sri","rina",
        "anna","becky","clara","diana","emma","flora","grace","hannah","ira","julia","karen","lisa",
        "maria","nina","olivia","paula","queen","rachel","sarah","tina","una","victoria","wendy",
        "yulia","zoe","amelia","bella","chloe","dahlia","erica","fiona","gia","helena"},
    superhero2 = {"superman","batman","spiderman","iron man","captain america","thor","hulk",
        "black panther","doctor strange","ant man","wonder woman","aquaman","the flash","green lantern",
        "deadpool","wolverine","venom","scarlet witch","black widow","hawkeye","loki","thanos","joker",
        "lex luthor","doctor octopus","green goblin","magneto","storm","cyclops","jean grey","rogue",
        "gambit","nightcrawler","colossus","beast","bishop","cable","goku","luffy","naruto","saitama",
        "all might","deku","bakugo","tanjiro","gojo","itadori","levi","eren","mikasa","sasuke"},
    chores2 = {"menyapu","mengepel","mencuci piring","mencuci baju","menyetrika","memasak","membersihkan kamar",
        "merapikan tempat tidur","membuang sampah","menyiram tanaman","mencuci mobil","menyedot debu",
        "menggosok lantai","mencuci jendela","memotong rumput","mengurus anak","berbelanja",
        "menyiapkan makan","mencuci tangan","membereskan meja","sapu","pel","lap","ember","sikat",
        "sponge","deterjen","sampo","sabun","cuci piring","cuci baju","jemur","lipat baju","siraman",
        "buang sampah","bersih kulkas","bersih kamar mandi","bersih dapur","rapikan sepatu","rapikan tas"},
    expensive2 = {"mobil mewah","jet privat","yacht","rumah mewah","jam tangan mahal","perhiasan",
        "emas","berlian","platinum","lukisan terkenal","patung","pesawat","helikopter","kapal pesiar",
        "saham","kripto","bitcoin","tanah","gedung","koleksi","ferrari","lamborghini","rolls royce",
        "rolex","iphone terbaru","laptop mahal","kamera mahal","piano","mansion","penthouse",
        "apartemen mewah","cincin berlian","kalung mutiara","barang antik","seni","mobil klasik",
        "motor mahal","trophy","emas batangan","perak","watch","diamond","jewelry","gold bar"},
    beach2 = {"pasir","laut","ombak","pantai","kelapa","payung","kursi pantai","handuk","bikini",
        "kacamata hitam","kerang","kepiting","bintang laut","ikan","perahu","kapal","layar",
        "selancar","papan selancar","voli pantai","matahari terbenam","es krim","minuman","istana pasir",
        "terumbu","garam","angin laut","sinar matahari","koral","pasir putih","batu karang","cangkang",
        "air laut","gelombang","deburan","pasir pantai","pantai pasir","resor","wisata pantai","snorkeling"},
    kitchen2 = {"kompor","panci","wajan","sendok","garpu","pisau","talenan","piring","gelas","cangkir",
        "teko","kulkas","microwave","oven","blender","mixer","toaster","rice cooker","dispenser",
        "wastafel","lemari","rak","spons","lap","serok","saringan","ulekan","cobek","spatula",
        "penjepit","gelas ukur","timbangan","tempat sampah","tisu","aluminium foil","plastic wrap",
        "tupperware","tea pot","coffee maker","kettle","grill","air fryer","slow cooker","pressure cooker",
        "steamer","kuali","baskom","nampan","sendok teh","sendok makan","panci rebus","wajan penggorengan"},
    bathroom2 = {"sabun","sikat gigi","pasta gigi","handuk","shower","bak mandi","kloset","wastafel",
        "cermin","sampo","kondisioner","odol","tisu","kertas toilet","ember","sapu","lantai","keramik",
        "pintu","tirai","rak","sabun cuci tangan","deodoran","sisir","gunting kuku","air","kamar mandi",
        "toilet","wc","bathtub","toilet brush","sabun mandi","lulur","lotion","hair dryer","baju ganti",
        "jubah mandi","keset","tempat sampah","ventilasi","lampu","kipas","ac","gantungan handuk",
        "tempat sabun","gelas kumur","waslap","handuk mandi","sikat wc","pembersih lantai"},
}

for k, list in pairs(EXTRA) do
    if not DB[k] then
        DB[k] = list
    else
        local seen = {}
        for _, w in ipairs(DB[k]) do seen[w] = true end
        for _, w in ipairs(list) do
            if not seen[w] then DB[k][#DB[k] + 1] = w seen[w] = true end
        end
    end
end

DB.noisy = {"klakson","horn","lonceng","bell","bel","alarm","sirene","siren","petir","guntur",
    "thunder","ledakan","explosion","bom","bomb","meriam","cannon","senjata api","gun","pistol",
    "drum","gendang","bedug","gong","cymbals","simbal","terompet","trumpet","trompet","saxophone",
    "suling","flute","gitar listrik","electric guitar","amplifier","speaker","headphone","microphone",
    "mikrofon","radio","tv","televisi","mesin cuci","vacuum","penyedot debu","blender","mixer",
    "toaster","kulkas","ac","kipas","mesin","motor","mobil","truk","bus","kereta","pesawat","helikopter",
    "kapal","peluit","whistle","peluit wasit","nos","klakson mobil","klakson motor","bel sekolah",
    "bel pintu","lonceng gereja","azan","bedug masjid","kentengan","tambur","timbangan","kicir kicir",
    "burung berkicau","kupu kupu","jangkrik","kecoa","nyamuk","lalat","tawon","lebah","serangga",
    "anjing menggonggong","kucing meong","ayam berkokok","bebek","kalkun","singa mengaum","harimau",
    "serigala","hiu","anak kecil menangis","bayi menangis","teriak","jeritan","scream","tertawa",
    "tawa","tepuk tangan","applause","sorakan","nyanyian","lagu keras","musik keras","bass",
    "subwoofer","sound system","speaker besar","karaoke","konser","festival","kembang api","petasan",
    "mercon","rocket","firecracker","suara keras","kebisingan","noise","bising","ribut","gaduh",
    "keributan","hurufara","gemuruh","deraian","tarik ulur","gergaji","bor","palu","paku",
    "tukang ledeng","tukang kayu","pabrik","mesin pabrik","traktor","mesin pertanian","forklift",
    "kereta api","monorail","subway","metro","tram","lalu lintas","macet","polisi","ambulans",
    "mobil pemadam","truk sampah","gerobak","kuda","sapi","kambing","domba","ayam jago","rove"}

local KEYS = {}
for k in pairs(DB) do KEYS[#KEYS+1] = k end
table.sort(KEYS)

local function matchKey(raw)
    if not raw then return nil end
    local s = raw:lower():gsub("^%s+",""):gsub("%s+$","")
    if DB[s] then return s end
    if ALIAS[s] then return ALIAS[s] end
    for _, k in ipairs(KEYS) do
        if s:find("%f[%w]"..k.."%f[%w]") then return k end
    end
    for p, k in pairs(ALIAS) do
        if s:find(p, 1, true) then return k end
    end
    return nil
end

local function isUiOk(o)
    local p = o
    while p and p ~= PG do
        local n = p.Name
        if n == "SettingsUI" or n == "CategoryPickUI" or n == "FeedbackUI"
           or n == "StoreUI" or n == "RewardsUI" or n == "InventoryUI"
           or n:find("NTA_",1,true) then return false end
        p = p.Parent
    end
    return true
end

local function detect()
    local strip = PG:FindFirstChild("CategoryStripGui")
    if strip then
        local s = strip:FindFirstChild("Strip")
        local lbl = s and s:FindFirstChild("CategoryLabel")
        if lbl and lbl:IsA("TextLabel") and lbl.Text ~= "" then return matchKey(lbl.Text) end
    end
    local round = PG:FindFirstChild("RoundUI")
    if round then
        local title = round:FindFirstChild("Title")
        local cat = title and title:FindFirstChild("Category")
        if cat and cat:IsA("TextLabel") and cat.Text ~= "" then return matchKey(cat.Text) end
    end
    for _, o in ipairs(PG:GetDescendants()) do
        if o:IsA("TextLabel") and isUiOk(o) and o.Visible and o.Text and #o.Text <= 60 then
            local k = matchKey(o.Text)
            if k then return k end
        end
    end
    return nil
end

local Submit = nil
pcall(function() Submit = RS:WaitForChild("Remotes"):WaitForChild("SubmitWord") end)

-- pastikan benar-benar sedang dalam round (bukan cuma UI lobby / meja lain)
local function isRoundActive()
    local round = PG:FindFirstChild("RoundUI")
    if not round then return false end
    local ok, enabled = pcall(function() return round.Enabled end)
    if not ok or not enabled then return false end
    local hud = round:FindFirstChild("Hud")
    if hud then
        local ok2, vis = pcall(function() return hud.Visible end)
        if ok2 and not vis then return false end
    end
    return true
end

local function setCat(k)
    if not k or not DB[k] then return end
    S.cat = k
    for i,v in ipairs(KEYS) do if v==k then S.ci=i end end
    if catSink then pcall(function() catSink(k) end) end
end

local function run()
    if S.running then return end
    if not Submit then
        pcall(function() Submit = RS:WaitForChild("Remotes"):WaitForChild("SubmitWord", 5) end)
    end
    if not Submit then log("SubmitWord tidak ketemu"); return end
    if type(DB) ~= "table" or type(S.cat) ~= "string" or type(DB[S.cat]) ~= "table" then
        log("Kategori invalid: " .. tostring(S.cat)); return
    end
    if type(S.seen) ~= "table" then S.seen = {} end
    if type(S.failed) ~= "table" then S.failed = {} end
    S.failed = {}
    local list = sortByRarity(DB[S.cat])
    S.running = true
    S.sent = 0
    S.total = #list
    log("START "..S.cat.." ("..S.total..")")
    task.spawn(function()
        for _,a in ipairs(list) do
            if not S.on or not S.running then break end
            if Config.MaxAnswers > 0 and S.sent >= Config.MaxAnswers then break end
            if Config.SkipDuplicates and S.seen[a] then
                -- lewati jawaban yang sudah pernah dikirim sesi ini
            else
                local ok, ferr = pcall(function() Submit:FireServer(a) end)
                if ok then
                    S.sent = S.sent + 1
                    S.seen[a] = true
                else
                    table.insert(S.failed, a)
                    if not S.loggedSubmitErr then
                        S.loggedSubmitErr = true
                        log("FIRE ERR: " .. tostring(ferr))
                    end
                end
            end
            if progressSink then pcall(function() progressSink(S.sent, S.total, S.cat) end) end
            task.wait(S.delay)
        end
        S.running = false
        log("SELESAI "..S.sent.."/"..S.total .. (S.failed[1] and (" | gagal "..#S.failed) or ""))
    end)
end

local function retryFailed(rounds)
    rounds = rounds or 1
    if S.running then return end
    if #S.failed == 0 then log("Tidak ada jawaban gagal"); return end
    if not Submit then
        pcall(function() Submit = RS:WaitForChild("Remotes"):WaitForChild("SubmitWord", 5) end)
    end
    if not Submit then log("SubmitWord tidak ketemu"); return end
    S.running = true
    local recovered = 0
    for r = 1, rounds do
        local batch = S.failed
        S.failed = {}
        for _, a in ipairs(batch) do
            local ok = pcall(function() Submit:FireServer(a) end)
            if ok then recovered = recovered + 1 else table.insert(S.failed, a) end
            task.wait(math.max(S.delay * 3, 0.30))
        end
        if #S.failed == 0 then break end
    end
    S.sent = S.sent + recovered
    S.running = false
    log("RETRY +" .. recovered .. " | sisa gagal " .. #S.failed)
end

-- AUTOPLAY: deteksi kategori tiap round, kirim otomatis, lalu siap untuk round berikutnya
local function startAutoLoop()
    task.spawn(function()
        while autoLoopAlive do
            task.wait(0.6)
            if not Config.AutoStartOnRound or not State.on or S.running then continue end
            if not isRoundActive() then lastAutoKey = nil continue end
            local k = detect()
            if k and k ~= lastAutoKey then
                lastAutoKey = k
                S.seen = {}
                setCat(k)
                log("AUTOPLAY => " .. k)
                run()
            elseif not k then
                lastAutoKey = nil
            end
        end
    end)
end
startAutoLoop()

