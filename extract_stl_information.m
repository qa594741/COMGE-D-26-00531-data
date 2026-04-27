clear

dbstop if error

folderPath = './ALLstl1';

folderType = '*.stl';

folderlist = dir(fullfile(folderPath, folderType));

fileCount = length(folderlist);

fprintf('文件夹 "%s" 中的文件stl数量为: %d\n', folderPath, fileCount);

stl = struct('ID', [], 'mesh',[]);

% i = 1;
% i=178
for i = 1:fileCount
    close all
    %  获取当前stl文件大的信息
    name = folderlist(i).name;
    folder = folderlist(i).folder;
    path = strcat(folder, '\', name);
    % 读取
    % path = 'J:\SXY\MATLAB\Archive\stl1\CFSC1.stl';
    % path = 'J:\SXY\MATLAB\Archive\STL\001.STL';
    [stlcoords] = READ_stl(path);
    
    % 可视化
    figNmae = figure;
    xco = squeeze( stlcoords(:,1,:) )';
    yco = squeeze( stlcoords(:,2,:) )';
    zco = squeeze( stlcoords(:,3,:) )';
    [hpat] = patch(xco,yco,zco,'b');
    axis equal
    
    % 1. 读取STL文件并转换为meshXYZ
    meshXYZ = stlcoords;  % 函数内部会调用此步骤
    % % 2. 查看meshXYZ的基本信息
    % fprintf('面片总数 N = %d\n', size(meshXYZ, 1));  % 输出第1维大小，即面片数
    % fprintf('第1个面片的3个顶点坐标：\n');
    % % 第1个面片（f=1）的3个顶点（第3维1~3）的X/Y/Z坐标（第2维1~3）
    % v1 = [meshXYZ(1,1,1), meshXYZ(1,2,1), meshXYZ(1,3,1)];  % 顶点1
    % v2 = [meshXYZ(1,1,2), meshXYZ(1,2,2), meshXYZ(1,3,2)];  % 顶点2
    % v3 = [meshXYZ(1,1,3), meshXYZ(1,2,3), meshXYZ(1,3,3)];  % 顶点3
    % disp(['V1: ', num2str(v1)]);
    % disp(['V2: ', num2str(v2)]);
    % disp(['V3: ', num2str(v3)]);
    
    meshXmin = min(min(meshXYZ(:,1,:)));  % X轴最小值
    meshXmax = max(max(meshXYZ(:,1,:)));  % X轴最大值
    meshYmin = min(min(meshXYZ(:,2,:)));
    meshYmax = max(max(meshXYZ(:,2,:)));
    meshZmin = min(min(meshXYZ(:,3,:)));
    meshZmax = max(max(meshXYZ(:,3,:)));
    % disp(['[Xmin Xmax]=[', num2str(meshXmin), ' ', num2str(meshXmax), ']']);
    % disp(['[Ymin Ymax]=[', num2str(meshYmin), ' ', num2str(meshYmax), ']']);
    % disp(['[Zmin Zmax]=[', num2str(meshZmin), ' ', num2str(meshZmax), ']']);

    
    dx =  ceil(meshXmax-meshXmin);
    dy =  ceil(meshYmax-meshYmin);
    dz =  ceil(meshZmax-meshZmin);

    while dx >=400 || dy >=400 || dz >=400
        dx = dx / 1.5;
        dy = dy / 1.5;
        dz = dz / 1.5;
    end
    dxx = 1;
    x_resolution = ceil(dx/dxx);
    y_resolution = ceil(dy/dxx);
    z_resolution = ceil(dz/dxx);

    [OUTPUTgrid] = VOXELISE(x_resolution, y_resolution, z_resolution, path, 'xyz');
    % surfaceVoxels = (OUTPUTgrid == 2);
    % Three_visual(surfaceVoxels)

    % %Show the voxelised result:
    % figure;
    % imagesc(squeeze(sum(OUTPUTgrid,1)));
    % colormap(gray(256));
    % xlabel('Z-direction');
    % ylabel('Y-direction');
    % title('Z-Y')
    % axis equal tight
    % 
    % figure;
    % imagesc(squeeze(sum(OUTPUTgrid,2)));
    % colormap(gray(256));
    % xlabel('Z-direction');
    % ylabel('X-direction');
    % title('Z-X')
    % axis equal tight
    % 
    % figure;
    % imagesc(squeeze(sum(OUTPUTgrid,3)));
    % colormap(gray(256));
    % xlabel('Y-direction');
    % ylabel('X-direction');
    % title('Y-X')
    % axis equal tight

    % fprintf("第%d个提取完毕！\n", i)
    stl(i).ID = sprintf('%03d', i);
    stl(i).mesh = OUTPUTgrid;
    stl(i).dxx = dxx;
    % stl(i).x_resolution = x_resolution;
    % stl(i).y_resolution = y_resolution;
    % stl(i).z_resolution = z_resolution;
    
    % savefig(figNmae, sprintf('./%s/fig/stl_%s.fig', folderPath(end-5:end), stl(i).ID));
    fileName = sprintf('./%s/mat/stl_%s.mat', folderPath(end-6:end), stl(i).ID);
    save(fileName, 'OUTPUTgrid', '-v7.3')
    fprintf("第%d个保存完毕!\n", i)
    % i = i+1
end

    % save('./ALLstl1/mat/stl267.mat', "stl", '-v7.3')

    




% OUTPUTgrid = imrotate(OUTPUTgrid,-90);

% % 逐层显示
% figure;
% h = imagesc(OUTPUTgrid(:,:,1));
% title('层 1');
% axis image; axis off;
% colormap(gray);
% 
% for k = 2:104
%     set(h, 'CData', OUTPUTgrid(:,:,k));
%     title(['层 ', num2str(k)]);
%     drawnow;
%     pause(0.2); % 控制动画速度
% end