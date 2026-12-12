How to migrate as many services as possible to own resources, minimizing the loss of time, money and functionality in the process, while controlling everything with code?
The purpose of this thesis is to migrate to self-hosted services responsible for game servers, DNS, photo and file storage and similar while using external services only as an enhancement for self-managed services.
All of this was achieved using Kubernetes, the Talos Linux operating system and Terraform.
Results show over 99.8% availability, successful data sample recovery from backups and cost comparable to subscriptions. During maintenance, no unexpected state drift was found related to this implementation and data access is in line with the  administrator's intention and rules.
In the end, we managed to create a stable and declarative system, restoring the ownership of the data, even though the biggest limitation is a single physical machine.
