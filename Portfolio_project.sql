--select *
--from PortfolioProject..CovidDeaths
--order by 3,4

--select *
--from PortfolioProject..CovidDeathsvaccine 
--where continent is not null
--order by 3,4


--select data that will be used

select location, date, total_cases, new_cases, total_deaths, population
from PortfolioProject..CovidDeaths
order by 1,2

--total cases vs total deaths
--likelihood of dying
select location, date, total_cases, total_deaths, (total_deaths/total_cases)* 100 as deathpercentage
from PortfolioProject..CovidDeaths
where location like '%states%'
order by 1,2

--total cases vs population
--what % of population got covid
select location, date, total_cases, total_deaths, population, (total_cases/population)* 100 as deathpercentage
from PortfolioProject..CovidDeaths
--where location like '%states%'
order by 1,2

--countries with highest infection rate compared to population

select location,population, Max(total_cases) as highestinfectioncount, max(total_cases/population)* 100 as percentagepopulationinfected
from PortfolioProject..CovidDeaths
--where location like '%states%'
group by location, population
order by percentagepopulationinfected desc

--break by continent


--continent with highest death count
select continent, max(cast(total_deaths as int)) as totaldeathcount
from PortfolioProject..CovidDeaths
where continent is not null
group by continent
order by totaldeathcount desc

--countries with death count per population
select location, max(cast(total_deaths as int)) as totaldeathcount
from PortfolioProject..CovidDeaths
where continent is not null
group by location
order by totaldeathcount desc

--global numbers
select  sum(new_cases) as total_cases, sum(cast(new_deaths as int)) as total_deaths, sum(cast(new_deaths as int))/sum(new_cases)*100 as deathpercentage
from PortfolioProject..CovidDeaths
where continent is not null
--group by date
order by 1,2

--total population vs vaccination
select dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations
,sum(cast(vac.new_vaccinations as int)) over (partition by dea.location order by dea.location, dea.date)
as rollingpeoplevaccinated
,(rollingpeoplevaccinated/population)*100
from PortfolioProject..CovidDeaths dea 
join PortfolioProject..CovidDeathsvaccine vac
	on dea.location = vac.location
	and dea.date = vac.date
where dea.continent is not null
order by 2,3

--use CTE
with popvsvac (continent, location, date, population, new_vaccination, rollingpeoplevaccinated)
as
(
select dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations
,sum(cast(vac.new_vaccinations as int)) over (partition by dea.location order by dea.location, dea.date)
as rollingpeoplevaccinated
--,(rollingpeoplevaccinated/population)*100
from PortfolioProject..CovidDeaths dea 
join PortfolioProject..CovidDeathsvaccine vac
	on dea.location = vac.location
	and dea.date = vac.date
where dea.continent is not null
--order by 2,3
)
select *,(rollingpeoplevaccinated/population)*100
from popvsvac


--temp table

drop table if exists #percentpopulationvaccinated
create table #percentpopulationvaccinated
( continent nvarchar(255),
location nvarchar(255),
date datetime,
population numeric,
new_vaccination numeric,
rollingpeoplevaccination numeric
)

insert into #percentpopulationvaccinated
select dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations
,sum(cast(vac.new_vaccinations as int)) over (partition by dea.location order by dea.location, dea.date)
as rollingpeoplevaccinated
--,(rollingpeoplevaccinated/population)*100
from PortfolioProject..CovidDeaths dea 
join PortfolioProject..CovidDeathsvaccine vac
	on dea.location = vac.location
	and dea.date = vac.date
--where dea.continent is not null
--order by 2,3

select *,(rollingpeoplevaccination/population)*100
from #percentpopulationvaccinated

--view to store data for later visualizations

create View percentpopulationvaccinted as
select dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations
,sum(cast(vac.new_vaccinations as int)) over (partition by dea.location order by dea.location, dea.date)
as rollingpeoplevaccinated
--,(rollingpeoplevaccinated/population)*100
from PortfolioProject..CovidDeaths dea 
join PortfolioProject..CovidDeathsvaccine vac
	on dea.location = vac.location
	and dea.date = vac.date
where dea.continent is not null
--order by 2,3

select *
from percentpopulationvaccinted