





function [CBT,IBT,ABT,CRT,IRT,ART] = simBattle(StepLength,BattleLength,CBI,IBI,ABI,CRI,IRI,ARI)
%Simulates a battle using the provided information
    %CBT stands for Cavalry Blue over Time, and so on and so fourth.
    %These should be (BattleLength) long vectors containing the number of
    %the specificed unit at each time step
    %
    %CBI stands for Cavalry Blue Initial
    
    %The amount of Cavalry Blue at a specific timestamp
    CBT=zeros(BattleLength,1);
    IBT=zeros(BattleLength,1);
    ABT=zeros(BattleLength,1);
    CRT=zeros(BattleLength,1);
    IRT=zeros(BattleLength,1);
    ART=zeros(BattleLength,1);
    

    %Initial Assignments for units over time
    CBT(1)=CBI;
    IBT(1)=IBI;
    ABT(1)=ABI;
    CRT(1)=CRI;
    IRT(1)=IRI;
    ART(1)=ARI;

    %The change (Derivative with respect to Time) in a unit (Cavalry,
    %Infantry, Artillery) for the color (Blue, Red)
    %Should only ever be negative
    DTCB=0;
    DTIB=0;
    DTAB=0;
    DTCR=0;
    DTIR=0;
    DTAR=0;

    for t = 2:BattleLength
        %Reset Variables for next time step
        DTCB=0;
        DTIB=0;
        DTAB=0;
        DTCR=0;
        DTIR=0;
        DTAR=0;

        %Calculations for the change in units for this time step
        %Uses the order of Blue, Red then Cavalry, Infantry, Artillery.
        %Calculations for the change in Blue Calavry
        %Blue Cavalry losses by red cavalry
        if (distCC <= CavRangeRed)

        else
        DTCB = DTCB - 0 - ? - ?;
        end


        %Assignments for the final numbers this time stamp
        CBT(t) = CBT(t-1) + DTCB;
    end

end