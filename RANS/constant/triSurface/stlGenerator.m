% stlGenerator.m is a Matlab script which generate a spanwise uniform 3D
% stl file. Please contact Benjamin Tsai (btsai@udel.edu) at the University
% of Delaware for more information.
% Last update: March 13, 2022.

%% Clear variables
clear all
clc
close all


%% 
% Define the parameters for the rectangle cylinder

x = 2.1;     % x-coordinate of the bottom-left corner
y = 1.45;     % y-coordinate of the bottom-left corner
width = 0.02; % length of the rectangle
height = 0.05 ; % width of the rectangle

% Number of points along each side
n_points = 20; % Total points per side

% Generate points along each side of the rectangle
% Bottom side (from bottom-left to bottom-right)
x_bottom = linspace(x, x+width, n_points);
y_bottom = repmat(y, 1, n_points);

% Right side (from bottom-right to top-right)
x_right = repmat(x+width, 1, n_points);
y_right = linspace(y, y+height, n_points);

% Top side (from top-right to top-left)
x_top = linspace(x+width, x, n_points);
y_top = repmat(y+height, 1, n_points);

% Left side (from top-left to bottom-left)
x_left = repmat(x, 1, n_points);
y_left = linspace(y+height, y, n_points);

% Combine all x and y coordinates into one array
x_coords = [x_bottom, x_right, x_top, x_left];
y_coords = [y_bottom, y_right, y_top, y_left];

% Plot the rectangle with the points
figure(111);
plot(x_coords, y_coords, '-o', 'LineWidth', 2);

% Add labels and set axis limits
xlabel('X');
ylabel('Y');

circle = [x_coords ;y_coords]';
circle = circle(1:end,:);

%% 

% % Define the parameters for the circle cylinder
% center = [12.32,0.6];  % center (0,1)
% R = 0.05;            % radius
% 
% % Create an array of angles from 0 to 2*pi
% theta = linspace(0, 2*pi, 100);
% 
% % Parametric equations for the circle
% x = center(1) + R * cos(theta);
% y = center(2) + R * sin(theta);
% 
% % Plot the circle
% plot(x, y, 'b-', 'LineWidth', 2);
% axis equal;
% 
% % Add labels and title
% xlabel('X-axis');
% ylabel('Y-axis');
% title('Circle with center (0,1) and radius 2');
% 
% % Display grid for better visualization
% grid on;
% 
% circle = [x ;y]';

%% Settings
% Specify the name of the input file. The input file should be a two-column
% cvs file with first column in x-coordinate and second column in vertical
% direction (can be either y or z depends on the coordinate system).
inpfile = 'example.csv';

% Definition the coordinate system in the input file (x-y or x-z plane)
planetype = 'yz'; % Specify 'xy' or 'xz'

% Define the name of the output stl file
stlname = 'cylinder';

% Specify the maximum and minimum spanwise coordinate
s0 = 0.00; % Specify min z if in x-y plane; specify min y if in x-z plane
s1 = 1.5; % Specify max z if in x-y plane; specify max y if in x-z plane

% Add an extra layer downward to the lowest point of the original profile
d = 0.5; % Specify 0 for no extra layer


%% Prepare variables for genrating stl file
% Construct grid points

% rawdata = dlmread(inpfile);
rawdata = circle;
x = rawdata(:,1);
v = rawdata(:,2);
[minv,I] = min(v);
if d < 0
    error('d should be greater than or equal to 0');
elseif d == 0
    if v(1)==minv && v(end)~=minv
        x = [x;x(end)];
        v = [v;minv];
    elseif v(1)~=minv && v(end)==minv
        x = [x(1);x];
        v = [minv;v];
    elseif v(1)~=minv && v(end)~=minv
        x = [x(1);x;x(end)];
        v = [minv;v;minv];
    end
else
    x = [x(1);x;x(end)];
    v = [minv-d;v;minv-d];
end
X = repmat(x,2,1);
V = repmat(v,2,1);
S = [s0*ones(size(x)) ; s1*ones(size(x))];

% This part is just manually added to avoid that extra plane that was
% generated. It can be further removed.
V(1) = V(2);
V(end/2) = V(2);
V(end/2+1) = V(2);
V(end) = V(2);
% X = X(2:end-1);
% V = V(2:end-1);
% S = S(2:end-1);

% Generate the triangulation
c = [(1:length(x))' [2:length(x) 1]'];
dt = delaunayTriangulation([x,v],c);
tf = isInterior(dt);
ConnectivityList = [dt.ConnectivityList(tf,:)
    dt.ConnectivityList(tf,:)+length(x)
    [c c(:,1)+length(x)]
    [c+length(x) c(:,2)]];


switch planetype
    case 'xy'
        TR = triangulation(ConnectivityList,[X V S]);
    case 'xz'
        TR = triangulation(ConnectivityList,[X S V]);
    case 'yz'
        TR = triangulation(ConnectivityList,[X V S]);        
end

% Demonstrate the mesh
trimesh(TR)
xlabel('x [m]')
ylabel('y [m]')
zlabel('z [m]')
axis equal


%% Generate the stl file
% Generate a raw stl file from matlab
stlwrite(TR,[stlname,'_tmp.stl'],'text')

% Reformat the stl file
fileID = fopen([stlname,'_tmp.stl']);
C = textscan(fileID,'%s','Delimiter','\n');
fclose(fileID);
C = C{1};
fileID = fopen([stlname,'.stl'],'w');
for ii = 1:length(C)
    M1 = strfind(C{ii},'MATLAB_1');
    if M1
        oldStr = C{ii};
        newStr = strrep(oldStr,'MATLAB_1',stlname);
        fprintf(fileID,'%s\n',newStr);
    end
    
    fn = strfind(C{ii},'facet normal');
    if fn
        fnC = cell2mat(textscan(C{ii},'facet normal %f %f %f','CollectOutput',1));
        fprintf(fileID,' facet normal %13.6e %13.6e %13.6e\n',fnC);
    end
    
    ol = strfind(C{ii},'outer loop');
    if ol
        fprintf(fileID,'   outer loop\n');
    end
    
    vt = strfind(C{ii},'vertex');
    if vt
        vtC = cell2mat(textscan(C{ii},'vertex %f %f %f','CollectOutput',1));
        fprintf(fileID,'     vertex %13.6e %13.6e %13.6e\n',vtC);
    end
    
    el = strfind(C{ii},'endloop');
    if el
        fprintf(fileID,'   endloop\n');
    end
    
    ef = strfind(C{ii},'endfacet');
    if ef
        fprintf(fileID,' endfacet\n');
    end
end
fclose(fileID);
delete([stlname,'_tmp.stl'])

%% 
figure(2)
plot(rawdata(:,1),rawdata(:,2),LineWidth=3)
