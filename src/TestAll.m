
addpath Codes1D
addpath Codes2D
addpath Codes3D
addpath ServiceRoutines
addpath CFD1D
addpath CFD2D
addpath Grid/
addpath Grid/CFD
addpath Grid/3D
addpath Grid/CNS2D
addpath Grid/Euler2D
addpath Grid/Maxwell2D
addpath Grid/Other

cpt = cputime;

EulerDriver1D   

PoissonCDriver1D

AdvecDriver1D                 

BurgersDriver1D               

HeatDriver1D                  

MaxwellDriver1D               

CurvedCNSDriver2D               

CurvedPoissonIPDGDriver2D

CurvedEulerDriver2D             

MaxwellCurvedDriver2D

CurvedINSDriver2D               

MaxwellDriver2D

EulerDriver2D                   

MaxwellHNonConDriver2D

EulerShockDriver2D              

PoissonDriver2D

MaxwellPNonConDriver2D

AdvecDriver3D

MaxwellDriver3D

PoissonIPDGDriver3D

alldemostook = cputime-cpt


