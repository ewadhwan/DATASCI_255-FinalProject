# What the application does:
   The application has several endpoints:

   * /lab/health returns the current date and time
   * /lab/hello/?name=<value> returns a JSON object formatted {Message: "Hello <value>"}
   * /lab/docs returns the OpenAPI documentation of the app
   * /lab/openapi.json returns the OpenAPI documentation of the app in JSON format
   * /lab/predict/ handles post requests that passes parameters to a SVR model. The model returns the predicted value of a house based on
     the properties of the neighborhood it's in (float). This endpoint takes in an object of type HousingInfo, the underlying parameters are:
        - MedInc median income in block group (float)
        - HouseAge median house age in block group (float)
        - AveRooms average number of rooms per household (float)
        - AveBedrms average number of bedrooms per household (float)
        - Population block group population (float)
        - AveOccup average number of household members
        - Latitude block group latitude (float from -90.0 to 90.0)
        - Longitude block group longitude (float from -180.0 to 180.0)
   * /lab/bulk-predict/ allows you to pass multiple entries to the same SVR model behind the predict endpoint in one API call. It returns a list of
   floats containing the predicted values of the houses. The /lab/bulk-predict/ endpoint expects a parameter called houses. Houses is a list of 
   HousingInfo objects. See /lab/predict/ endpoint for the underlying parameters and types. 
   * /project/bulk-predict/ allows you to pass multipe phrases to a lanugage classification model hosted on Huggingface. It returns a list of
   a list of dictionaries, each containing each word's classification (POSITIVE/NEGATIVE) and score. This endpoint takes in an input called "text", which
   is a list of words/phrases. An example input: { "text": ["example 1", "example 2"]}
# How to deploy the application:
   The application is deployed on Kubernetes Using Kustomize. The appplication can be deployed locally or to the cloud.
   
   ### To Deploy Locally
     1. Start minikube locally using `minikube start --kubernetes-version=v1.32.1`.
     2. Once minikube is running, set kubectl context to minikube: `kubectl config use-context minikube`
     3. Navigate to the dev k8's directory within the lab4 folder: `cd .k8s/overlays/dev`
     4. Apply the kustomize.YAML file: `kubectl apply -k .`
     5. Note: All resources are deployed to the w255 namespace.
   
   ### To Deploy to EKS 
     1. Log into AWS with SSO: `aws sso login --profile ucberkeley-sso`
     2. Authenticate to the EKS cluster: `aws eks update-kubeconfig --name eks-datasci255-students --profile ucberkeley-student`
     3. Set the kubectl context to EKS: `kubectl config use-context arn:aws:eks:us-west-2:650251712107:cluster/eks-datasci255-students`
     4. Navigate to the prod K8's directory within the lab4 folder: `cd .k8s/overlays/prod`
     5. Apply the kustomize.YAML file: `kubectl apply -k .`  
     6. Note: All resources are deployed to the ewadhwan namespace.

# How to run the application

   ### Locally on Minikube
   
   Once all deployments and services are running in minikube, the API application can be accessed through port forwarding. The yaml file
   for the python API service specifies port 8000 as the port the app is listening on. To access this app locally, run 
   `kubectl port-forward svc/prediction-service --namespace=w255 8000:8000. The app can now be accessed from a browser on localhost:8000. The user can then pass
   parameters to the API through a browswer (http://localhost:8000/hello/?name=Elana) or a curl command from the
   command line. Example of a call to the /predict endpoint from the command line:
   curl -X post -H 'Content-Type: application/json' localhost:8000/lab/predict -d \
   [
   {"MedInc": 100000.0, "HouseAge": 42.5, "AveRooms": 3.5, "AveBedrms": 1.2, "Population": 2000.0, "AveOccup": 2.5, "Latitude": 75.5, "Longitude": -120.2}
   ]

   ### On the EKS Cluster
   
   Once everything is deployed in EKS, the lab API application can be accessed at https://ewadhwan.mids255.com/lab/{endpoint}. The project API appication can be accessed
   at https://ewadhwan.mids255.com/project/{endpoint}. The app can be accessed either
   through the browser or by a curl request from the command line. For accessing the lab API:
   ```
    NAMESPACE=ewadhwan
    curl -X 'POST' "https://${NAMESPACE}.mids255.com/lab/bulk-predict" -L -H 'Content-Type: application/json' -d '{"houses": [{ "MedInc": 8.3252, "HouseAge": 42, "AveRooms": 6.98, "AveBedrms": 1.02, "Population": 322, "AveOccup": 2.55, "Latitude": 37.88, "Longitude": -122.23 }]}'
   ```
   For accessing the project API:
   ```
    NAMESPACE=ewadhwan
    curl -X 'POST' "https://${NAMESPACE}.mids255.com/project/bulk-predict" -L -H 'Content-Type: application/json' -d '{"text": ["example 1", "example 2"]}'
   ```
# How to test the application

   The application is tested using Pytest. Pytest runs a series of tests for each endpoint. For the "happy path", the pytest test asserts that the endpoint returns a status code of 200.
   For requests with endpoints that aren't defined, pytest requires the app to return a 404 status code. For requests with missing or invalid parameters, pytest requires the app to return a
   422 status code. The predict endpoint was tested with the happy path, invalid longitude and latitude values, missing parameters, extra parameters, and incorrectly typed parameters.

   To test that caching is working as expected, exec onto the redis deployment pod. Using redis-cli, run the KEYS * command to ensure that calls to the python API are stored in the cache.
