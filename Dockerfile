# Use the official .NET 9 runtime image as base
FROM mcr.microsoft.com/dotnet/aspnet:9.0 AS base
WORKDIR /app
EXPOSE 8080
EXPOSE 8081

# Use the .NET 9 SDK for building
FROM mcr.microsoft.com/dotnet/sdk:9.0 AS build
ARG BUILD_CONFIGURATION=Release
WORKDIR /src

# Copy the project file and restore dependencies
COPY ["WebAPIWithDockerK8s/WebAPIWithDockerK8s.csproj", "WebAPIWithDockerK8s/"]
RUN dotnet restore "WebAPIWithDockerK8s/WebAPIWithDockerK8s.csproj"

# Copy the rest of the source code
COPY . .
WORKDIR "/src/WebAPIWithDockerK8s"

# Build the application
RUN dotnet build "WebAPIWithDockerK8s.csproj" -c $BUILD_CONFIGURATION -o /app/build

# Publish the application
FROM build AS publish
ARG BUILD_CONFIGURATION=Release
RUN dotnet publish "WebAPIWithDockerK8s.csproj" -c $BUILD_CONFIGURATION -o /app/publish /p:UseAppHost=false

# Final stage - create the runtime image
FROM base AS final
WORKDIR /app
COPY --from=publish /app/publish .
ENTRYPOINT ["dotnet", "WebAPIWithDockerK8s.dll"]
