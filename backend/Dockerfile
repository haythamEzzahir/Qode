# Builds the Qode AI backend into a small self-contained image.
# Used by free hosts such as Render or Koyeb.

# 1. Compile the server to a native executable.
FROM dart:stable AS build

WORKDIR /app
COPY pubspec.yaml pubspec.lock ./
RUN dart pub get
COPY . .
RUN dart compile exe bin/server.dart -o /app/server

# 2. Runtime image: only the executable and its shared libraries.
FROM scratch
COPY --from=build /runtime/ /
COPY --from=build /app/server /app/server

# The hosting platform overrides PORT; 8080 is the local default.
ENV PORT=8080
EXPOSE 8080

CMD ["/app/server"]
