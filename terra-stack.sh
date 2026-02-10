#!/bin/sh

TF_VAR_FILE="$(pwd)/common/terraform.tfvars"
PROVIDER_FILE="$(pwd)/common/provider.tf"
DATA_FILE="$(pwd)/common/data.tf"
COMMON_FOLDER="$(pwd)/common"

bold=$(tput bold)
normal=$(tput sgr0)

# chmod 644 -R $COMMON_DATA
chmod 644 $TF_VAR_FILE $PROVIDER_FILE $DATA_FILE


STACKS="main-stack alb-controller karpenter kp-provisioner external-dns jenkins monitoring-stack"
#STACKS2="alb-controller"

echo "Please select an option:"
echo "1) Apply a single stack"
echo "2) Apply all stacks"
echo "3) Create S3 Bucket for remote backend"
echo "4) Copy data.tf to all stacks (except main-stack)"
echo "5) Replace s3-backend data to all stacks"
echo "6) Destroy all stacks"
echo "7) Destroy a single stack"


#Read choice of user
read choice

if [ $choice -eq 1 ]; then
  echo "\n Please provide the name of the stack you want to apply:"
  echo "1) main-stack \n2) alb-controller \n3) karpenter \n4) external-dns"
  echo "5) jenkins \n6) database \n7) monitoring-stack \n8) ecr-repo-lc \n9) kp-provisioner"

  read stack_choice

  case $stack_choice in
    1)
      selected_stack="main-stack"
      ;;
    2)
      selected_stack="alb-controller"
      ;;
    3)
      selected_stack="karpenter"
      ;;
    4)
      selected_stack="external-dns"
      ;;
    5)
      selected_stack="jenkins"
      ;;
    6)
      selected_stack="database"
      ;;
    7)
      selected_stack="monitoring-stack"
      ;;
    8)
      selected_stack="ecr-repo-lc"
      ;;
    9)
      selected_stack="kp-provisioner"
      ;;
    *)
      echo "Invalid input. Please enter 1, 2, or 3."
      exit 1
      ;;
  esac
  
  echo "\n Executing Terraform commands for the $selected_stack \n"
  
    cd $selected_stack
    terraform init
    if [ $? -ne 0 ]; then
        echo "\n An error occurred during the 'terraform init' process for the $selected_stack, Exiting the operation."
        exit 1
    fi

    #terraform plan

    terraform apply -auto-approve -var-file=$TF_VAR_FILE
    if [ $? -ne 0 ]; then
        echo "\n An error occurred during the 'terraform apply' process for the $selected_stack, Exiting the operation."
        exit 1
    fi

  echo "\n Terraform action for $selected_stack has been successfully completed.\n"  
    cd ..

elif [ $choice -eq 2 ]; then

  for stack in $STACKS; do
    echo "\n Executing Terraform commands for the $stack \n\n"
    cd $stack
    
    terraform init
    if [ $? -ne 0 ]; then
        echo "\n An error occurred during the 'terraform init' process for the $stack, Exiting the operation."
        exit 1
    fi

    #terraform plan

    terraform apply -auto-approve -var-file=$TF_VAR_FILE
    if [ $? -ne 0 ]; then
        echo "\n An error occurred during the 'terraform apply' process for the $stack, Exiting the operation."
        exit 1
    fi
    cd ..
    
    echo "\n\nTerraform action for the $stack has been successfully completed.\n"
    # sleep 5            #5 sec Break
  done
  echo "\n\n"${bold}Congratulations! Your infrastructure has been deployed successfully.${normal}""

#S3 Remote Backend
elif [ $choice -eq 3 ]; then
  selected_stack="s3-backend"
  echo "\n Executing Terraform commands for the S3-Backend \n"
    cd $selected_stack
    terraform init
    if [ $? -ne 0 ]; then
        echo "\n An error occurred during the 'terraform init' process for the $selected_stack, Exiting the operation."
        exit 1
    fi

    #terraform plan
    
    terraform apply -auto-approve -var-file=$TF_VAR_FILE
    #terraform apply -auto-approve
    if [ $? -ne 0 ]; then
        echo "\n An error occurred during the 'terraform init' process for the $selected_stack, Exiting the operation."
        exit 1
    fi
    cd ..
    # sleep 5            #5 sec Break
    echo "\n\n"${bold} Successfully executed all Terraform commands for the terraform s3-backend.${normal}""

#data.tf copied over all stacks
elif [ $choice -eq 4 ]; then
  echo "\n Propagating data.tf & provider.tf across all stacks (excluding main-stack)..."
  for stack in $STACKS; do
    if [ "$stack" != "main-stack" ] && [ "$stack" != "kp-provisioner" ]; then
      cp "${COMMON_FOLDER}/data.tf" "${stack}/data.tf"
      cp "${COMMON_FOLDER}/provider.tf" "${stack}/provider.tf"
      echo "\n Successfully replicated data.tf and provider.tf in $stack"
    
    elif [ "$stack" = "kp-provisioner" ]; then
      cp "${COMMON_FOLDER}/data.tf" "${stack}/data.tf"
      echo "\n data.tf has been copied to $stack"
    fi
  done
  echo "\n Finished copying data.tf and provider.tf to all stacks (excluding main-stack)."

elif [ $choice -eq 5 ]; then
  echo "\n Incorporating values from terraform.tfvars into main.tf...\n"

  bucket_name=$(grep "remote_bucket_name" $TF_VAR_FILE | awk -F '=' '{print $2}' | tr -d ' "')
  region=$(grep "region" $TF_VAR_FILE | awk -F '=' '{print $2}' | tr -d ' "')
  project_name=$(grep "project_name" $TF_VAR_FILE | awk -F '=' '{print $2}' | tr -d ' "')
  profile=$(grep "profile" $TF_VAR_FILE | awk -F '=' '{print $2}' | tr -d ' "')
  dynamodb_table_name=$(grep "dynamodb_table_name" $TF_VAR_FILE | awk -F '=' '{print $2}' | tr -d ' "')

  for stack in $STACKS; do
  # Replace actual values in main.tf with the corresponding variables from terraform.tfvars
    sed -i.bak "/terraform {/,/}/{s/bucket *= *\"[^\"]*\"/bucket = \"$bucket_name\"/; s/region *= *\"[^\"]*\"/region = \"$region\"/; s/profile *= *\"[^\"]*\"/profile = \"$profile\"/; s/dynamodb_table *= *\"[^\"]*\"/dynamodb_table = \"$dynamodb_table_name\"/; s/\(key *= *\"\)[^/]*\/[^/]*/\1$region\/$project_name/}" "$stack/main.tf"
    rm "$stack/main.tf.bak"
    echo "\n Update complete for $stack"  
  done

  #Align the terraform scripts
  terraform fmt -recursive >/dev/null 2>&1
  cd ..
  echo "\n\n ${bold}All main.tf files have been updated with s3-backend.${normal}"

#Destroy All Stacks
elif [ $choice -eq 6 ]; then
  echo "\n\n${bold}Start stack destruction in reverse order...${normal}"
  for stack in $(echo "$STACKS" | tr ' ' '\n' | tac); do
  echo "\n start terraform resource destruction for $stack"
  cd $stack
  terraform init
    if [ $? -ne 0 ]; then
        echo "\n An error occurred during the 'terraform init' process for the $selected_stack, Exiting the operation."
        exit 1
    fi
  
  terraform destroy -auto-approve -var-file=$TF_VAR_FILE
    if [ $? -ne 0 ]; then
        echo "\n An error occurred during the 'terraform destroy' process for the $selected_stack, Exiting the operation."
        exit 1
    fi
    cd ..
    echo "\n Terraform resource destruction for $stack has been successfully completed."
    
  done
  echo "\n\n${bold}Congratulations! All stacks have been successfully destroyed.${normal}"

#Destroy a single stack
elif [ $choice -eq 7 ]; then

  echo "\n Please select one of the following stacks to destroy:"
  echo "1) main-stack \n2) alb-controller \n3) karpenter \n4) external-dns"
  echo "5) jenkins \n6) database \n7) monitoring-stack \n8) ecr-repo-lc \n9) kp-provisioner"

  read stack_choice

  case $stack_choice in
    1)
      selected_stack="main-stack"
      ;;
    2)
      selected_stack="alb-controller"
      ;;
    3)
      selected_stack="karpenter"
      ;;
    4)
      selected_stack="external-dns"
      ;;
    5)
      selected_stack="jenkins"
      ;;
    6)
      selected_stack="database"
      ;;
    7)
      selected_stack="monitoring-stack"
      ;;
    8)
      selected_stack="ecr-repo-lc"
      ;;
    9)
      selected_stack="kp-provisioner"
      ;;
    *)
      echo "Invalid input. Please enter number between 1-8."
      exit 1
      ;;
  esac
  
  echo "\n Executing Terraform commands for the $selected_stack \n"
  
    cd $selected_stack
    terraform init
    if [ $? -ne 0 ]; then
        echo "\n An error occurred during the 'terraform init' process for the $selected_stack, Exiting the operation."
        exit 1
    fi
    
    terraform destroy -auto-approve -var-file=$TF_VAR_FILE
    if [ $? -ne 0 ]; then
        echo "\n An error occurred during the 'terraform init' process for the $selected_stack, Exiting the operation."
        exit 1
    fi

    cd ..

    echo "\n $selected_stack has been successfully destroyed."

else
  echo "\nInvalid input. Please enter 1 or 2."
  exit 1
fi
