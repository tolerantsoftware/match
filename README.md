# Package Content

```
+-- config-cluster       
|   +-- node1
|      +-- matchserviceconfig.xml  # an example configuration for the cluster node 1
|   +-- node2
|      +-- matchserviceconfig.xml  # an example configuration for the cluster node 2
+-- compose.yml                    # an example configuration for docker compose
+-- compose-cluster.yml            # an cluster example configuration for docker compose
+-- README.md
```


# Usage

## Starting the container

The container can be started using the following command:

```sh
docker compose up -d
```

The `docker compose` command should be executed from the directory containing the `compose.yml` file.

## Stopping the container

An running container can be stopped using the following command:

```sh
docker compose down
```

The `docker compose` command should be executed from the directory containing the `compose.yml` file.

## Starting a batch process
>**Note**
> The Match container must be running to execute this command. <br>
> The config file must exist inside the container.

A batch process can be started using the following command:

```sh
docker compose exec match matchBatch.sh <configFilename> <projectId> 
```

The negative matching batch example can be started using the following command:
```sh
docker compose exec match matchBatch.sh examples/match_batch_example_negative/config/match_batch_example_negative.xml matchBatchNEGATIVContacts 
```

The reference matching batch example can be started using the following command:
```sh
docker compose exec match matchBatch.sh examples/match_batch_example_reference/config/match_batch_example_reference.xml matchBatchREFCompanies 
```

The self-matching batch example can be started using the following command:
```sh
docker compose exec match matchBatch.sh examples/match_batch_example_self/config/match_batch_example_self.xml matchBatchSELFCompanies 
```

## Starting an initial load process
>**Note**
> The Match container must be running to execute this command. <br>
> The config file must exist inside the container.

An initial load process can be started using the following command:

```sh
docker compose exec match matchAdmin.sh --local [--user <username> --pass <password>] --cmd "stop project <projectid>"
docker compose exec match matchInitialLoad.sh [-delete-backlog|-keep-backlog] <configFilename> <projectId>
docker compose exec match matchAdmin.sh --local [--user <username> --pass <password>] --cmd "start project <projectid>"
```

The initial load example can be started using the following command:

```sh
docker compose exec match matchAdmin.sh --local --user admin --pass admin --cmd "stop project matchProject-1"
docker compose exec match matchInitialLoad.sh [-delete-backlog|-keep-backlog] config/matchserviceconfig.xml matchProject-1
docker compose exec match matchAdmin.sh --local --user admin --pass admin --cmd "start project matchProject-1"
```

## Match as a cluster

Match can be used in a cluster setup for redundancy purposes.

A Match cluster can be started with the following command:

```sh
docker compose -f compose-cluster.yml up -d 
```

The `docker compose` command should be executed from the directory containing the `compose-cluster.yml` file, otherwise use the -f parameter for specifying the filepath.

A Match cluster can be stopped with the following command:

```sh
docker compose -f compose-cluster.yml down
```

The `docker compose` command should be executed from the directory containing the `compose-cluster.yml` file, otherwise use the -f parameter for specifying the filepath.

# License

TOLERANT Match is licensed under a commercial license. This means that the software can only be used for commercial purposes, and that the user must have a valid license to use the software. To get a valid license, please contact <support@tolerant-software.de>

