
%Lanchester's square law with three unit types per side (cavalry, infantry,
%artillery). Like the original square law there is no distance, no targeting
%rules and no events: every unit type kills every enemy type at a CONSTANT
%rate, and splits its fire over the enemy types in FIXED proportions. That
%makes it a linear ODE system with an exact solution, so the numerical
%methods can be checked against it:
%   1. exact solution (matrix exponential)
%   2. ode45, stopped by an event when the first unit type reaches zero
%   3. fixed-step Euler (as in the main model) at three step sizes
%
%State z = [UK cav; UK inf; UK guns; FR cav; FR inf; FR guns]
%   dR/dt = -KB*B      (UK losses caused by each French type)
%   dB/dt = -KR*R      (French losses caused by each UK type)
%   so dz/dt = M*z with M = [0 -KB; -KR 0]
%With one type per side this reduces to the original law dR/dt = -b*B, dB/dt = -r*R.

%% Parameters
crew = 12;                     % men per gun (to weight guns when splitting fire)

%Kill rates (constants): how many enemy one attacking unit puts out of action per
%second, if ALL its fire went at that target. Rows = attacking type
%[cav; inf; guns], columns = target [cav inf guns]. Losses of guns are counted in
%guns. Values are the main model's rates at close range, rounded.
UKrate = [1.6e-4  4.0e-4  4.0e-5;      % one UK cavalryman
          1.9e-4  2.3e-5  1.9e-6;      % one UK infantryman (squares vs cavalry)
          4.8e-2  7.2e-2  1.4e-4];     % one UK gun
FRrate = [4.8e-4  8.0e-5  4.0e-6;      % one French cavalryman
          1.9e-5  1.9e-5  1.6e-6;      % one French infantryman
          2.0e-2  2.0e-2  1.1e-4];     % one French gun

R0 = [6475; 16000; 78];        % UK cavalry, infantry, guns
B0 = [11000; 48000; 246];      % French cavalry, infantry, guns
names = ["UK cav","UK inf","UK guns","FR cav","FR inf","FR guns"];

%Fixed fire split: every attacker divides its fire over the enemy types in
%proportion to their STARTING numbers (guns weighted by crew). Keeping this
%fixed is what keeps the system linear, as in the original square law.
sR = [R0(1); R0(2); crew*R0(3)];  sR = sR/sum(sR);   % share of French fire on each UK type
sB = [B0(1); B0(2); crew*B0(3)];  sB = sB/sum(sB);   % share of UK fire on each French type

%Coupling matrices: KB(i,j) = UK type i lost per French type-j unit per second
KB = (FRrate').*sR;
KR = (UKrate').*sB;
M  = [zeros(3) -KB; -KR zeros(3)];
z0 = [R0; B0];

%% Eigenvalues: generalise the +-sqrt(r*b) of the original square law
lam = eig(M);                  % equals +-sqrt(eig(KB*KR))
kmax = max(real(lam));         % fastest growth rate sets the time scale

%% 1. ode45 with an event: stop when the first unit type reaches zero
%(after that the fixed fire split no longer makes sense)
opts = odeset('RelTol',1e-9,'AbsTol',1e-6,'Events',@anyTypeGone);
[tO,zO,tE,zE,iE] = ode45(@(t,z) M*z, [0 20*3600], z0, opts);
Tend = tE(1);

%% 2. Exact solution at the ode45 times and at the end
zex = @(t) expm(M*t)*z0;
zExO = zeros(numel(tO),6);
for i = 1:numel(tO), zExO(i,:) = zex(tO(i))'; end

%% 3. Fixed-step Euler at three step sizes
dts = [10 60 600];
eul = struct();
for j = 1:numel(dts)
    dt = dts(j);
    t = 0; z = z0'; T = t; Z = z;
    while t + dt <= Tend
        z = max(0, z + dt*(M*z')');
        t = t + dt;
        T(end+1,1) = t; Z(end+1,:) = z; %#ok<AGROW>
    end
    E = zeros(numel(T),1);
    for i = 1:numel(T), E(i) = max(abs(Z(i,:) - zex(T(i))')); end
    eul(j).t = T; eul(j).z = Z; eul(j).err = E;
end

%% Results
fprintf('\nEigenvalues of M (1/s):\n'); disp(lam.');
fprintf('Time scale 1/k_max = %.2f h\n', 1/kmax/3600);
fprintf('First unit type gone: %s after %.2f h\n\n', names(iE(1)), Tend/3600);
fprintf('%-12s','Strength at end'); fprintf('%10s',names); fprintf('\n');
fprintf('%-12s','Exact');  fprintf('%10.0f',zex(Tend)'); fprintf('\n');
fprintf('%-12s','ode45');  fprintf('%10.0f',zE(1,:));   fprintf('\n');
for j = 1:numel(dts)
    fprintf('%-12s',sprintf('Euler %d s',dts(j))); fprintf('%10.0f',eul(j).z(end,:));
    fprintf('   (max error %.1f)\n', max(eul(j).err));
end
fprintf('ode45 max error: %.3g\n', max(max(abs(zO - zExO))));

%% Plot 1: each unit type over time
th = linspace(0,Tend,300); Zth = zeros(numel(th),6);
for i = 1:numel(th), Zth(i,:) = zex(th(i))'; end
idx = round(linspace(1,numel(tO),20));
figure('Name','Three-type Lanchester');
subplot(2,1,1); hold on
cols = {'r','r','r','b','b','b'}; ls = {'--','-','','--','-',''};
for k = [1 2 4 5]
    plot(th/60, Zth(:,k), [cols{k} ls{k}], 'LineWidth', 1.5);
end
for k = [1 2 4 5]
    plot(tO(idx)/60, zO(idx,k), [cols{k} 'o']);
end
grid on; legend(names([1 2 4 5]), 'Location', 'eastoutside');
xlabel('Time (minutes)'); ylabel('Soldiers remaining');
title('Cavalry and infantry: exact (lines) and ode45 (circles)')
subplot(2,1,2); hold on
plot(th/60, Zth(:,3), 'r-', th/60, Zth(:,6), 'b-', 'LineWidth', 1.5);
plot(tO(idx)/60, zO(idx,3), 'ro', tO(idx)/60, zO(idx,6), 'bo');
grid on; legend(names([3 6]), 'Location', 'eastoutside');
xlabel('Time (minutes)'); ylabel('Guns in action');
title('Artillery')

%% Plot 2: numerical error
figure('Name','Three-type error');
semilogy(tO/60, max(abs(zO - zExO),[],2) + eps, 'k-', 'LineWidth', 1.5); hold on
st = {'r--','m--','c--'};
for j = 1:numel(dts)
    semilogy(eul(j).t/60, eul(j).err + eps, st{j}, 'LineWidth', 1.5);
end
grid on
legend('ode45','Euler dt = 10 s','Euler dt = 60 s','Euler dt = 600 s','Location','southeast');
xlabel('Time (minutes)'); ylabel('Largest error over all unit types');
title('Euler error grows in proportion to the step size')

%% Plot 3: eigenvalues
figure('Name','Eigenvalues');
plot(real(lam), imag(lam), 'kx', 'MarkerSize', 12, 'LineWidth', 2); hold on
xline(0,'k:'); yline(0,'k:');
grid on; xlabel('Real part (1/s)'); ylabel('Imaginary part (1/s)');
title('Eigenvalues of M: real pairs = growth/decay, imaginary pair = oscillating mode')

%% Event function for ode45
function [value, isterminal, direction] = anyTypeGone(~, z)
%Stops ode45 when any unit type's strength falls to zero
    value = z;
    isterminal = ones(6,1);
    direction = -ones(6,1);
end