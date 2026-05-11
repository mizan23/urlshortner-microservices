from locust import HttpUser, between, task


class UrlShortenerUser(HttpUser):
    wait_time = between(0.1, 0.5)

    @task
    def dashboard(self):
        self.client.get("/")
