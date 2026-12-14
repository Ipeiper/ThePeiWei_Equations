%Parameters

%This is the length of each step of the simulation in seconds
StepLength= 10;   % [A] 60 s too coarse (cavalry moved ~330 m/step)
%This is how many steps one full run through of the simulation takes
BattleLength= 18000/StepLength;   % 5 h; 18000 steps x 60 s was 300 h
%red is UK
%blue is france
%these numbers are for first half of the battle

% [C] fraction of each force engaged at once; calibrated to rough losses
engagement= 0.01;
% [A] guns bombarded steadily all afternoon, so far more were firing at once
engagementArt= 0.1;
% [S] Wellington held the reverse slope; Grand Battery static until ~18:00
RED_DEFENSIVE= true;
BLUE_ARTILLERY_FIXED= true;

CBI= 11000;   % [S] HistoryNet
IBI= 48000;   % [S] HistoryNet
ABI= 246;     % [S] guns, National Army Museum
CRI=6475;     % [S] British-only cavalry, warhistory.org
IRI=16000;    % [A] ~25k British minus cav and gunners
ARI=78;       % [A] British-only guns (160 was all Allied)
% distances in m (yd midpoints x 0.9144)
distCC_init=1783;
distCI_init=1554;
distCA_init=1417;
distIC_init=1463;
distII_init=1234;
distIA_init=1097;
distAC_init=943;    % Grand Battery 200 m forward of the French line [S] Project Hougoumont
distAI_init=714;
distAA_init=577;
%Speed in battle in meters per second
CBSpeed=3.1;                 % [S] trot ~7 mph; 5.56 is top charge speed
IBSpeed=0.823;               % [S] 76 paces/min x 65 cm
if BLUE_ARTILLERY_FIXED
    ABSpeed=0;
else
    ABSpeed=0.823/3;         % [A] heavy guns in mud
end
%Atk range in meters, this is where units transition from close range to
%long range attack.
CBAtkRange=3;
IBAtkRange= 1;
ABAtkRange=500;              % [S] French canister 400-600 m
%This is attack of a certain unit against the enemy unit of that type. for
%example, cavalry might be better against artillery than other infantry.
crew= 12;                    % [S] ~12 men/gun; converts men hit to guns lost
CBAtkC= engagement*6e-4;            % [A] per cavalryman per s
CBAtkI= engagement*1e-4;            % [S] squares held
CBAtkA= engagement*5e-6;            % [S] gunners fled to squares, guns kept
IBAtkC= engagement*(1/30)*(5/6);    % [S] 2 shots/min, 1 in 6 misfire
IBAtkI= engagement*(1/30)*(5/6);
IBAtkA= engagement*(1/30)*(5/6)/crew;
ABAtkC= engagementArt*(1.5/60)*0.3;    % [S] 1-2 rds/min; [A] 0.3 reverse-slope visibility
ABAtkI= engagementArt*(1.5/60)*0.3;
ABAtkA= engagementArt*(1.5/60)*0.003;  % [S] ~3 guns lost in 1.5 h counter-battery
%ranged attack effectiveness equations, these are annonymous functions that
%take in distance
% [S] range tests 60/40/13% @100/200/300 yd; [A] x0.1 battlefield
IBAtkEqu= @(dist) 0.1*interp1([0 91 183 274 300],[0.75 0.6 0.4 0.13 0],dist,'linear',0);
% [S] roundshot max 900 m; [A] ~1 casualty/shot inside 400 m
ABAtkEqu= @(dist) interp1([0 400 700 900],[1 1 0.5 0],dist,'linear',0);
%The melee attack effectiveness of the infantry and artillery
IBMAtk= 0.03;                % [A] bayonet clashes rare
IBOverrunRange= 30;          % [A] distance at which infantry rushes a battery
IBOverrunA= engagement*1e-4; % [A] ~7 guns taken by ~500 men in ~2 min
% [S] canister 55 hits @200 yd, 6 @600 yd; 3 vs 2 rds/min; [A] x0.2
ABMAtkEqu= @(dist) 1.5*0.2*interp1([0 183 366 549],[70 55 30 6],dist,'linear',0);
% targets: first alive type in priority list within reach (m), else nearest
CBTarEqu= @(C,I,A,dC,dI,dA) pickTarget([C I A],[dC dI dA],["I","A","C"],[300 50 300]); % [S] attacked squares; guns only when on top of them
IBTarEqu= @(C,I,A,dC,dI,dA) pickTarget([C I A],[dC dI dA],["A","I","C"],[IBOverrunRange 300 300]); % [A] rush guns when close, else fire at what's in front
ABTarEqu= @(C,I,A,dC,dI,dA) pickTarget([C I A],[dC dI dA],["I","C","A"],900); % [S] soften line for d'Erlon

%
%Red
%

if RED_DEFENSIVE
    CRSpeed=0; IRSpeed=0; ARSpeed=0;
else
    CRSpeed=3.1;             % [S] trot
    IRSpeed=0.9525;          % [S] 75 paces/min x 30 in
    ARSpeed= 0.9525/2;       % [A] lighter guns
end
CRAtkRange=3;
IRAtkRange=1;
ARAtkRange=320;              % [S] no canister beyond 350 yd
CRAtkC= engagement*4e-4;            % [A] 0.8 x French
CRAtkI= engagement*1e-3;            % [S] ~3,000 prisoners from d'Erlon in ~12 min
CRAtkA= engagement*1e-4;            % [S] cut down Grand Battery gunners
IRAtkC= engagement*(1/30);          % [S] 2 shots/min
IRAtkI= engagement*(1/30);
IRAtkA= engagement*(1/30)/crew;
ARAtkC= engagementArt*(2/60)*1.0;      % [S] 2 rds/min
ARAtkI= engagementArt*(2/60)*1.5;      % [A] deep French columns
ARAtkA= engagementArt*(2/60)*0.003;
IRAtkEqu= IBAtkEqu;          % same musket
ARAtkEqu= @(dist) interp1([0 400 650 800],[1 1 0.5 0],dist,'linear',0);  % 800 m max
%The melee attack effectiveness of the infantry and artillery
IRMAtk=0.03;                 
ARMAtkEqu= ABMAtkEqu;        
CRTarEqu= @(C,I,A,dC,dI,dA) pickTarget([C I A],[dC dI dA],["I","A","C"],300); % [S] d'Erlon, then guns
IRTarEqu= @(C,I,A,dC,dI,dA) pickTarget([C I A],[dC dI dA],["C","I","A"],300); % [A] squares vs cavalry
ARTarEqu= @(C,I,A,dC,dI,dA) pickTarget([C I A],[dC dI dA],["I","C","A"],800); % [A] troops before guns


[CBT,IBT,ABT,CRT,IRT,ART,simEnd,Kill] = simBattle(StepLength,BattleLength, ...
    CBI,IBI,ABI,CRI,IRI,ARI, ...
    distCC_init,distCI_init,distCA_init, ...
    distIC_init,distII_init,distIA_init, ...
    distAC_init,distAI_init,distAA_init, ...
    CBSpeed,IBSpeed,ABSpeed,...
    CBAtkRange,IBAtkRange,ABAtkRange, ...
    CBAtkC,CBAtkI,CBAtkA, ...
    IBAtkC,IBAtkI,IBAtkA, ...
    ABAtkC,ABAtkI,ABAtkA, ...
    IBAtkEqu,ABAtkEqu,...
    IBMAtk,ABMAtkEqu,...   
    IBOverrunRange,IBOverrunA,...
    CBTarEqu,IBTarEqu,ABTarEqu,...
    CRSpeed,IRSpeed,ARSpeed,...
    CRAtkRange,IRAtkRange,ARAtkRange, ...
    CRAtkC,CRAtkI,CRAtkA, ...
    IRAtkC,IRAtkI,IRAtkA, ...
    ARAtkC,ARAtkI,ARAtkA, ...
    IRAtkEqu,ARAtkEqu, ...
    IRMAtk,ARMAtkEqu,...   
    CRTarEqu,IRTarEqu,ARTarEqu);

%Plot troop counts
tMin=(0:simEnd-1)*StepLength/60;
figure; subplot(2,1,1); hold on
plot(tMin,IBT(1:simEnd),'b-'); plot(tMin,CBT(1:simEnd),'b--');
plot(tMin,IRT(1:simEnd),'r-'); plot(tMin,CRT(1:simEnd),'r--');
legend('French inf','French cav','UK inf','UK cav'); ylabel('men'); grid on
subplot(2,1,2); hold on
plot(tMin,ABT(1:simEnd),'b-'); plot(tMin,ART(1:simEnd),'r-');
legend('French guns','UK guns'); xlabel('minutes'); ylabel('guns'); grid on

%Damage breakdown: who hit whom
nm=["cav","inf","guns"];
totUK=reshape(sum(Kill(1:simEnd,1:9),1),3,3)';    % rows attacker, cols target
totFR=reshape(sum(Kill(1:simEnd,10:18),1),3,3)';
figure;
subplot(1,2,1);
xUK=categorical("UK "+nm,"UK "+nm);
bar(xUK,totUK(:,1:2),'stacked'); grid on
legend('French cav','French inf','Location','northwest'); ylabel('men killed/wounded')
title(sprintf("Damage by UK (French guns lost: %.0f)",sum(totUK(:,3))))
subplot(1,2,2);
xFR=categorical("FR "+nm,"FR "+nm);
bar(xFR,totFR(:,1:2),'stacked'); grid on
legend('UK cav','UK inf','Location','northwest'); ylabel('men killed/wounded')
title(sprintf("Damage by France (UK guns lost: %.0f)",sum(totFR(:,3))))

%Who hit whom over time
labels=strings(1,18);
for a=1:3
    for b=1:3
        labels(3*(a-1)+b)="UK "+nm(a)+" -> FR "+nm(b);
        labels(9+3*(a-1)+b)="FR "+nm(a)+" -> UK "+nm(b);
    end
end
cumK=cumsum(Kill(1:simEnd,:),1);
show=find(cumK(end,:)>=1);   % skip pairs that did nothing
figure; hold on
for k=show
    if k<=9, st='-'; else, st='--'; end
    plot(tMin,cumK(:,k),st,'LineWidth',1.5);
end
legend(labels(show),'Location','northwest'); grid on
xlabel('minutes'); ylabel('cumulative losses (guns for "guns" targets)')
title('Who hit whom over time (solid = UK, dashed = France)')




%
%
%
%
%Function
%
%
%
%

function [CBT,IBT,ABT,CRT,IRT,ART,simEnd,Kill] = simBattle(StepLength,BattleLength, ...
    CBI,IBI,ABI,CRI,IRI,ARI, ...
    distCC_init,distCI_init,distCA_init, ...
    distIC_init,distII_init,distIA_init, ...
    distAC_init,distAI_init,distAA_init, ...
    CBSpeed,IBSpeed,ABSpeed,...
    CBAtkRange,IBAtkRange,ABAtkRange, ...
    CBAtkC,CBAtkI,CBAtkA, ...
    IBAtkC,IBAtkI,IBAtkA, ...
    ABAtkC,ABAtkI,ABAtkA, ...
    IBAtkEqu,ABAtkEqu, ...
    IBMAtk,ABMAtkEqu,...
    IBOverrunRange,IBOverrunA,...
    CBTarEqu,IBTarEqu,ABTarEqu,...
    CRSpeed,IRSpeed,ARSpeed,...
    CRAtkRange,IRAtkRange,ARAtkRange, ...
    CRAtkC,CRAtkI,CRAtkA, ...
    IRAtkC,IRAtkI,IRAtkA, ...
    ARAtkC,ARAtkI,ARAtkA, ...
    IRAtkEqu,ARAtkEqu, ...
    IRMAtk,ARMAtkEqu,...
    CRTarEqu,IRTarEqu,ARTarEqu)
%Simulates a battle using the provided information
    %StepLength defines how long, in seconds, each step is
    %BattleLength is how long the battle will last in steps
    %
    %
    %CBT stands for Cavalry Blue over Time, and so on and so fourth.
    %These should be (BattleLength) long vectors containing the number of
    %the specificed unit at each time step
    %CBI stands for Cavalry Blue Initial, etc
    %distCC_init stands for the initial distance between the Blue Cavalry
    %and the Red Cavalry in meters
    %CBSpeed is the speed that the cavalry moves across the field toward
    %the other side (also known as how fast its distance shrinks) in mps
    %CBAtkRange is the distance from the unit where it changes from its
    %long range attack to its short range one.
    %CBAtkC means the Cavalry Blue attack against Cavalry, so how effective
    %blues cavalry is against reds cavalry per second
    %IBAtkEqu is the equation (anonymous function) that defines the
    %effectiveness (from 0-1) of the attack per second, as a funciton of distance in
    %meters
    %CBTarEqu is an annonymous function that outputs either "C", "I", or "A" when
    %provdied with Cavalry troops, Infantry troops, Artillery troops, Distance to C, Distance to I, Distance to A. effectively
    %it dictates which enemy unit is being targeted and attacked. Only one
    %can be targeted at a time and if the output is anything other than C,I
    %or A, It will throw an error. They calculate target at the start of
    %every step before they attack
    %M capitalized in the name like ABMAtkEqu, means its the melee or close
    %range number for that unit
    %
    %
    %
    %
    
    %The amount of Cavalry Blue at a specific timestamp
    CBT=zeros(BattleLength,1);
    IBT=zeros(BattleLength,1);
    ABT=zeros(BattleLength,1);
    CRT=zeros(BattleLength,1);
    IRT=zeros(BattleLength,1);
    ART=zeros(BattleLength,1);
    % who hit whom each step: cols 1-9 UK attacker->French target, 10-18 French->UK
    % col = 3*(attacker-1)+target, order cav,inf,guns (guns counted in guns)
    Kill=zeros(BattleLength,18);
    dmg=0;
    

    %Initial Assignments for units over time
    CBT(1)=CBI;
    IBT(1)=IBI;
    ABT(1)=ABI;
    CRT(1)=CRI;
    IRT(1)=IRI;
    ART(1)=ARI;

    %Initial distance Assignments
    distCC = distCC_init;
    distCI = distCI_init;
    distCA = distCA_init;
    distIC = distIC_init;
    distII = distII_init;
    distIA = distIA_init;
    distAC = distAC_init;
    distAI = distAI_init;
    distAA = distAA_init;

    %Target Definitions
    tarCB = "C";
    tarIB = "C";
    tarAB = "C";
    tarCR = "C";
    tarIR = "C";
    tarAR = "C";
    

    %The change (Derivative with respect to Time) in a unit (Cavalry,
    %Infantry, Artillery) for the color (Blue, Red)
    %Should only ever be negative
    DTCB=0;
    DTIB=0;
    DTAB=0;
    DTCR=0;
    DTIR=0;
    DTAR=0;

    %Winner Display
    teamWon="None";

    %Demots the simestep of the end of the simulation
    simEnd = 2;

    %
    %
    % MAIN BATTLE LOOP
    %
    %



    for t = 2:BattleLength
        %increment simEnd
        simEnd=t;

        %Reset Variables for next time step
        DTCB=0;
        DTIB=0;
        DTAB=0;
        DTCR=0;
        DTIR=0;
        DTAR=0;
        
        cavBlue=CBT(t-1);
        cavRed=CRT(t-1);
        infBlue= IBT(t-1);
        infRed= IRT(t-1);
        artBlue= ABT(t-1);
        artRed= ART(t-1);

        %Targeting Calculations

        tarCB = CBTarEqu(CRT(t-1),IRT(t-1),ART(t-1),distCC,distCI,distCA);
        tarIB = IBTarEqu(CRT(t-1),IRT(t-1),ART(t-1),distIC,distII,distIA);
        tarAB = ABTarEqu(CRT(t-1),IRT(t-1),ART(t-1),distAC,distAI,distAA);
        tarCR = CRTarEqu(CBT(t-1),IBT(t-1),ABT(t-1),distCC,distIC,distAC);
        tarIR = IRTarEqu(CBT(t-1),IBT(t-1),ABT(t-1),distCI,distII,distAI);
        tarAR = ARTarEqu(CBT(t-1),IBT(t-1),ABT(t-1),distCA,distIA,distAA);

        targets = [tarCB, tarIB, tarAB, tarCR, tarIR, tarAR];
        if any(~ismember(targets, ["C", "I", "A"]))
            error('Targeting equations must return "C", "I", or "A".');
        end

        %Calculations for the change in units for this time step
        %Uses the order of Blue, Red then Cavalry, Infantry, Artillery.
        %Calculations for the change in Blue Calavry

        %
        %Blue Troops
        %

        %Blue Cavalry

        %Blue Cavalry losses by Red Cavalry
        if (distCC <= CRAtkRange && tarCR == "C")
            %melee
            dmg = CRAtkC*cavRed*StepLength; DTCB = DTCB - dmg;
        elseif (tarCR ~= "C")
            %Not Targeted
            dmg = 0; DTCB = DTCB - dmg;
        else
            %Ranged
            dmg = 0; DTCB = DTCB - dmg;
        end
        Kill(t,1) = min(dmg,cavBlue);   % record who hit whom
        %Blue Cavalry losses by Red Infantry
        if (distCI<= IRAtkRange && tarIR == "C")
            %Melee
            dmg = IRAtkC*infRed*IRMAtk*StepLength; DTCB = DTCB - dmg;
        elseif (tarIR ~= "C")
            %Not Targeted
            dmg = 0; DTCB = DTCB - dmg;
        else
            %Ranged
            dmg = IRAtkC*infRed*IRAtkEqu(distCI)*StepLength; DTCB = DTCB - dmg;
        end
        Kill(t,4) = min(dmg,cavBlue);   % record who hit whom
        %Blue Cavalry losses by Red Artillery
        if (distCA<= ARAtkRange && tarAR == "C")
            %close range
            dmg = ARAtkC*artRed*ARMAtkEqu(distCA)*StepLength; DTCB = DTCB - dmg;
        elseif (tarAR ~= "C")
            %Not Targeted
            dmg = 0; DTCB = DTCB - dmg;
        else
            %Ranged
            dmg = ARAtkC*artRed*ARAtkEqu(distCA)*StepLength; DTCB = DTCB - dmg;
        end
        Kill(t,7) = min(dmg,cavBlue);   % record who hit whom

        %Blue Infantry

        %Blue Infantry losses by Red Cavalry
        if (distIC <= CRAtkRange && tarCR == "I")
            %melee
            dmg = CRAtkI*cavRed*StepLength; DTIB = DTIB - dmg;
        elseif (tarCR ~= "I")
            %Not Targeted
            dmg = 0; DTIB = DTIB - dmg;
        else
            %Ranged
            dmg = 0; DTIB = DTIB - dmg;
        end
        Kill(t,2) = min(dmg,infBlue);   % record who hit whom
        %Blue Infantry losses by Red Infantry
        if (distII<= IRAtkRange && tarIR == "I")
            %Melee
            dmg = IRAtkI*infRed*IRMAtk*StepLength; DTIB = DTIB - dmg;
        elseif (tarIR ~= "I")
            %Not Targeted
            dmg = 0; DTIB = DTIB - dmg;
        else
            %Ranged
            dmg = IRAtkI*infRed*IRAtkEqu(distII)*StepLength; DTIB = DTIB - dmg;
        end
        Kill(t,5) = min(dmg,infBlue);   % record who hit whom
        %Blue Infantry losses by Red Artillery
        if (distIA<= ARAtkRange && tarAR == "I")
            %close range
            dmg = ARAtkI*artRed*ARMAtkEqu(distIA)*StepLength; DTIB = DTIB - dmg;
        elseif (tarAR ~= "I")
            %Not Targeted
            dmg = 0; DTIB = DTIB - dmg;
        else
            %Ranged
            dmg = ARAtkI*artRed*ARAtkEqu(distIA)*StepLength; DTIB = DTIB - dmg;
        end
        Kill(t,8) = min(dmg,infBlue);   % record who hit whom

        %Blue Artillery

        %Blue Artillery losses by Red Cavalry
        if (distAC <= CRAtkRange && tarCR == "A")
            %melee
            dmg = CRAtkA*cavRed*StepLength; DTAB = DTAB - dmg;
        elseif (tarCR ~= "A")
            %Not Targeted
            dmg = 0; DTAB = DTAB - dmg;
        else
            %Ranged
            dmg = 0; DTAB = DTAB - dmg;
        end
        Kill(t,3) = min(dmg,artBlue);   % record who hit whom
        %Blue Artillery losses by Red Infantry
        if (distAI<= IRAtkRange && tarIR == "A")
            %Melee
            dmg = IRAtkA*infRed*IRMAtk*StepLength; DTAB = DTAB - dmg;
        elseif (tarIR ~= "A")
            %Not Targeted
            dmg = 0; DTAB = DTAB - dmg;
        else
            %Ranged
            dmg = IRAtkA*infRed*IRAtkEqu(distAI)*StepLength; DTAB = DTAB - dmg;
        end
        Kill(t,6) = min(dmg,artBlue);   % record who hit whom
        %Blue Artillery losses by Red Artillery
        if (distAA<= ARAtkRange && tarAR == "A")
            %close range
            dmg = ARAtkA*artRed*ARMAtkEqu(distAA)*StepLength; DTAB = DTAB - dmg;
        elseif (tarAR ~= "A")
            %Not Targeted
            dmg = 0; DTAB = DTAB - dmg;
        else
            %Ranged
            dmg = ARAtkA*artRed*ARAtkEqu(distAA)*StepLength; DTAB = DTAB - dmg;
        end 
        Kill(t,9) = min(dmg,artBlue);   % record who hit whom

        %
        %Red Troops
        %

        %Red Cavalry

        %Red Cavalry losses by Blue Cavalry
        if (distCC <= CBAtkRange && tarCB == "C")
            %melee
            dmg = CBAtkC*cavBlue*StepLength; DTCR = DTCR - dmg;
        elseif (tarCB ~= "C")
            %Not Targeted
            dmg = 0; DTCR = DTCR - dmg;
        else
            %Ranged
            dmg = 0; DTCR = DTCR - dmg;
        end
        Kill(t,10) = min(dmg,cavRed);   % record who hit whom
        %Red Cavalry losses by Blue Infantry
        if (distIC<= IBAtkRange && tarIB == "C")
            %Melee
            dmg = IBAtkC*infBlue*IBMAtk*StepLength; DTCR = DTCR - dmg;
        elseif (tarIB ~= "C")
            %Not Targeted
            dmg = 0; DTCR = DTCR - dmg;
        else
            %Ranged
            dmg = IBAtkC*infBlue*IBAtkEqu(distIC)*StepLength; DTCR = DTCR - dmg;
        end
        Kill(t,13) = min(dmg,cavRed);   % record who hit whom
        %Red Cavalry losses by Blue Artillery
        if (distAC<= ABAtkRange && tarAB == "C")
            %close range
            dmg = ABAtkC*artBlue*ABMAtkEqu(distAC)*StepLength; DTCR = DTCR - dmg;
        elseif (tarAB ~= "C")
            %Not Targeted
            dmg = 0; DTCR = DTCR - dmg;
        else
            %Ranged
            dmg = ABAtkC*artBlue*ABAtkEqu(distAC)*StepLength; DTCR = DTCR - dmg;
        end
        Kill(t,16) = min(dmg,cavRed);   % record who hit whom

        %Red Infantry

        %Red Infantry losses by Blue Cavalry
        if (distCI <= CBAtkRange && tarCB == "I")
            %melee
            dmg = CBAtkI*cavBlue*StepLength; DTIR = DTIR - dmg;
        elseif (tarCB ~= "I")
            %Not Targeted
            dmg = 0; DTIR = DTIR - dmg;
        else
            %Ranged
            dmg = 0; DTIR = DTIR - dmg;
        end
        Kill(t,11) = min(dmg,infRed);   % record who hit whom
        %Red Infantry losses by Blue Infantry
        if (distII<= IBAtkRange && tarIB == "I")
            %Melee
            dmg = IBAtkI*infBlue*IBMAtk*StepLength; DTIR = DTIR - dmg;
        elseif (tarIB ~= "I")
            %Not Targeted
            dmg = 0; DTIR = DTIR - dmg;
        else
            %Ranged
            dmg = IBAtkI*infBlue*IBAtkEqu(distII)*StepLength; DTIR = DTIR - dmg;
        end
        Kill(t,14) = min(dmg,infRed);   % record who hit whom
        %Red Infantry losses by Blue Artillery
        if (distAI<= ABAtkRange && tarAB == "I")
            %close range
            dmg = ABAtkI*artBlue*ABMAtkEqu(distAI)*StepLength; DTIR = DTIR - dmg;
        elseif (tarAB ~= "I")
            %Not Targeted
            dmg = 0; DTIR = DTIR - dmg;
        else
            %Ranged
            dmg = ABAtkI*artBlue*ABAtkEqu(distAI)*StepLength; DTIR = DTIR - dmg;
        end
        Kill(t,17) = min(dmg,infRed);   % record who hit whom

        %Red Artillery

        %Red Artillery losses by Blue Cavalry
        if (distCA <= CBAtkRange && tarCB == "A")
            %melee
            dmg = CBAtkA*cavBlue*StepLength; DTAR = DTAR - dmg;
        elseif (tarCB ~= "A")
            %Not Targeted
            dmg = 0; DTAR = DTAR - dmg;
        else
            %Ranged
            dmg = 0; DTAR = DTAR - dmg;
        end
        Kill(t,12) = min(dmg,artRed);   % record who hit whom
        %Red Artillery losses by Blue Infantry
        if (distIA<= IBOverrunRange && tarIB == "A")
            %Melee (battery overrun)
            dmg = IBOverrunA*infBlue*StepLength; DTAR = DTAR - dmg;
        elseif (tarIB ~= "A")
            %Not Targeted
            dmg = 0; DTAR = DTAR - dmg;
        else
            %Ranged
            dmg = IBAtkA*infBlue*IBAtkEqu(distIA)*StepLength; DTAR = DTAR - dmg;
        end
        Kill(t,15) = min(dmg,artRed);   % record who hit whom
        %Red Artillery losses by Blue Artillery
        if (distAA<= ABAtkRange && tarAB == "A")
            %close range
            dmg = ABAtkA*artBlue*ABMAtkEqu(distAA)*StepLength; DTAR = DTAR - dmg;
        elseif (tarAB ~= "A")
            %Not Targeted
            dmg = 0; DTAR = DTAR - dmg;
        else
            %Ranged
            dmg = ABAtkA*artBlue*ABAtkEqu(distAA)*StepLength; DTAR = DTAR - dmg;
        end    
        Kill(t,18) = min(dmg,artRed);   % record who hit whom




        %Assignments for the final numbers this time stamp
        CBT(t) = max(0,CBT(t-1) + DTCB);
        IBT(t) = max(0,IBT(t-1) + DTIB);
        ABT(t) = max(0,ABT(t-1) + DTAB);
        CRT(t) = max(0,CRT(t-1) + DTCR);
        IRT(t) = max(0,IRT(t-1) + DTIR);
        ART(t) = max(0,ART(t-1) + DTAR);

        if (CBT(t)+IBT(t)+ABT(t) <= 0)  
            teamWon="Red";
            break
        elseif (CRT(t)+IRT(t)+ART(t) <=0)
            teamWon="Blue";
            break
        end
         

        %Change distance
        distCC = max(0,distCC - CBSpeed*StepLength - CRSpeed*StepLength);
        distCI = max(0,distCI - CBSpeed*StepLength - IRSpeed*StepLength);
        distCA = max(0,distCA - CBSpeed*StepLength - ARSpeed*StepLength);
        distIC = max(0,distIC - IBSpeed*StepLength - CRSpeed*StepLength);
        distII = max(0,distII - IBSpeed*StepLength - IRSpeed*StepLength);
        distIA = max(0,distIA - IBSpeed*StepLength - ARSpeed*StepLength);
        distAC = max(0,distAC - ABSpeed*StepLength - CRSpeed*StepLength);
        distAI = max(0,distAI - ABSpeed*StepLength - IRSpeed*StepLength);
        distAA = max(0,distAA - ABSpeed*StepLength - ARSpeed*StepLength);
    end
%Victory display
% if no side is destroyed, winner = side keeping the larger share of its men
redLeft  = (CRT(simEnd)+IRT(simEnd))/(CRI+IRI);
blueLeft = (CBT(simEnd)+IBT(simEnd))/(CBI+IBI);
if ismember(teamWon,["Red","Blue"])  
    how = " (enemy destroyed)";
else
    if redLeft > blueLeft, teamWon="Red"; else, teamWon="Blue"; end
    how = " on remaining strength";
end
msg = sprintf("The %s Won%s after %.1f h\nUK (Red): %.0f%% of men left, %.0f men lost\nFrance (Blue): %.0f%% of men left, %.0f men lost", ...
    teamWon, how, simEnd*StepLength/3600, ...
    100*redLeft,  (CRI+IRI)-(CRT(simEnd)+IRT(simEnd)), ...
    100*blueLeft, (CBI+IBI)-(CBT(simEnd)+IBT(simEnd)));
disp(msg);
msgbox(msg,"Result");   % pop-up window
end


function tar = pickTarget(counts,dists,priority,reach)
%Returns the first type in priority that is alive and within reach (m),
%otherwise the nearest alive enemy type. counts/dists ordered [C I A].
%reach can be one number or one per priority entry.
    names=["C","I","A"];
    alive=counts>0;
    if isscalar(reach), reach=repmat(reach,1,numel(priority)); end
    for j=1:numel(priority)
        k=find(names==priority(j),1);
        if alive(k) && dists(k)<=reach(j)
            tar=priority(j); return
        end
    end
    d=dists; d(~alive)=Inf;
    [~,k]=min(d);
    tar=names(k);
end