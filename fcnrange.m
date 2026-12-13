% Ultralytics 🚀 AGPL-3.0 License - https://ultralytics.com/license

function [r, dx, rs] = fcnrange(v1,v2)
%accepts nxm arrays, one vector per row

if nargin==1 
    dx=v1;
else
    dx=v2-v1;
end
rs = sum(dx.^2,2);
r=sqrt(rs);